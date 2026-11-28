package hive_manager

import (
	"errors"
	"fmt"
	"io/fs"
	"net"
	"os"
	"path/filepath"
	fp "path/filepath"
	"strings"
	"sync"
	"time"
	"unilib/models"
	"unilib/models/common_dto"
	"unilib/models/messages"
	"unilib/network"
	"unilib/services"
	"unilib/storage"
	"unilib/utils"
)

type HiveManager struct {
	config          *models.HiveConfig[ProcessorContext]
	Db              *storage.HiveStorage
	fileTreeManager *services.FileTreeManager
	backupManager   *services.BackupManager
	ratelimit       *services.RatelimitManager

	fileCertPath string
	fileKeyPath  string

	server    *network.TlsServer
	findAgent *network.UdpAgent
	procs     map[string]network.Processor[ProcessorContext]

	connectedDevices      map[int](chan messages.Signal)
	connectedDevicesMutex sync.RWMutex

	signupTill     *time.Time
	signupCallback func(token string, remoteIP string) bool
}

type ProcessorContext struct {
	Fields     map[string]string
	DeviceId   *int
	RemoteAddr net.Addr
	Hive       *HiveManager
}

func NewHiveManager(config *models.HiveConfig[ProcessorContext]) (*HiveManager, error) {
	if config == nil {
		return nil, errors.New("unable to initialize HiveManager without config")
	}

	if err := config.Validate(); err != nil {
		return nil, fmt.Errorf("wrong HiveManager config: %w", err)
	}

	procs := make(map[string]network.Processor[ProcessorContext], len(config.Processors))
	for _, proc := range config.Processors {
		procs[proc.GetInfo().Slug] = proc
	}

	return &HiveManager{
		config:          config,
		fileTreeManager: services.NewFileTreeManager(),
		ratelimit: services.NewRatelimitManager(map[string]services.SectionLimit{
			"GetThumbnails": {Bound: time.Second, Count: 5},
		}),

		findAgent: network.NewUdpAgent(config.ListenPort),
		procs:     procs,

		connectedDevices: make(map[int]chan messages.Signal),
	}, nil
}

func (hm *HiveManager) StartServer() error {
	err := hm.initializeHive()
	if err != nil {
		return fmt.Errorf("cannot initialize HiveManager: %w", err)
	}

	hm.server = network.NewTlsServer(hm.fileCertPath, hm.fileKeyPath, 16, hm.initialConnectionProcessor)
	err = hm.server.Serve(hm.config.ListenInterface, hm.config.ListenPort)
	if err != nil {
		return fmt.Errorf("cannot start server: %w", err)
	}

	hm.Db = storage.NewHiveStorage(
		fp.Join(hm.config.WorkingPath, "sqlite.db"),
		fp.Join(hm.config.WorkingPath, "meta.db"),
	)

	if !hm.config.DisableUdpBeacon {
		err = hm.findAgent.StartListener("BitHive")
		if err != nil {
			return fmt.Errorf("cannot start find agent: %w", err)
		}
	}

	if hm.config.BackupContentPath != "" {
		hm.backupManager = services.NewBackupManager(120, hm.config.ContentPath, hm.config.BackupContentPath,
			hm.Db, hm.fileTreeManager)
		hm.backupManager.Start()
	}

	return nil
}

func (hm *HiveManager) StopServer() error {
	if hm.backupManager != nil {
		hm.backupManager.Stop()
		hm.backupManager = nil
	}
	err1 := hm.server.Stop()
	err2 := hm.findAgent.StopListener()
	err3 := hm.Db.Close()
	if err1 != nil {
		return err1
	}
	if err2 != nil {
		return err2
	}
	if err3 != nil {
		return err3
	}

	hm.connectedDevicesMutex.Lock()
	for devId := range hm.connectedDevices {
		close(hm.connectedDevices[devId])
	}
	hm.connectedDevicesMutex.Unlock()

	return nil
}

func (hm *HiveManager) RegisterSignupCallback(callback func(args []any) bool, till time.Time) {
	hm.signupCallback = func(token string, remoteIP string) bool {
		return callback([]any{token, remoteIP})
	}
	hm.signupTill = &till
}

func (hm *HiveManager) ListDevicesForSignal() []int {
	hm.connectedDevicesMutex.RLock()
	result := make([]int, len(hm.connectedDevices))
	idx := 0
	for deviceId := range hm.connectedDevices {
		result[idx] = deviceId
		idx += 1
	}
	hm.connectedDevicesMutex.RUnlock()
	return result
}

func (hm *HiveManager) SendSignal(deviceId int, signal messages.Signal) error {
	if devChan, ok := hm.connectedDevices[deviceId]; ok {
		devChan <- signal
		return nil
	}

	return fmt.Errorf("device not found")
}

func (hm *HiveManager) GetContentPath() string {
	return hm.config.ContentPath
}

func (hm *HiveManager) initialConnectionProcessor(conn net.Conn) error {
	defer utils.TryRecover()
	defer conn.Close()
	cw := network.NewConnWrapper(&conn, hm.buildConnWrapperHandlers())

	msg, err := cw.Read(1, messages.MsgTypeInitialHello)
	if err != nil {
		return fmt.Errorf("cannot get initial hello: %w", err)
	}

	var deviceId *int
	switch m := msg.(type) {
	case *messages.InitialHello:
		if proc, ok := hm.procs[m.ProcessorSlug]; ok {
			if proc.GetInfo().NeedAuth {
				token, ok := m.Fields["TOKEN"]
				if !ok {
					return fmt.Errorf("auth failed: token not provided")
				}
				if deviceId = hm.checkAuth(token); deviceId == nil {
					return fmt.Errorf("auth failed")
				}
			}
			procCtx := ProcessorContext{
				Fields:     m.Fields,
				DeviceId:   deviceId,
				RemoteAddr: conn.RemoteAddr(),
				Hive:       hm,
			}
			if _, err := proc.Process(cw, procCtx); err != nil {
				return fmt.Errorf("error while processing %s: %w", m.ProcessorSlug, err)
			}
		}
	default:
		return fmt.Errorf("wrong message type")
	}

	return nil
}

func (hm *HiveManager) buildConnWrapperHandlers() []messages.Message {
	return []messages.Message{
		&messages.InitialHello{},
		&messages.StatusFlag{},
		&messages.SimpleRequest{},
		&messages.DeviceBackupSettingsMsg{},
		&messages.Signal{},
		&messages.FileTreeMsg{},
		&messages.FileUploadMsg{},
		&messages.ListTreeMsg{},
		&messages.GetThumbnailsMsg{},
	}
}

func (hm *HiveManager) checkAuth(token string) *int {
	if id, ok := hm.Db.GetDeviceId(token); ok {
		return &id
	}

	return nil
}

func (hm *HiveManager) initializeHive() error {
	hm.fileCertPath = fp.Join(hm.config.WorkingPath, "cert.pem")
	hm.fileKeyPath = fp.Join(hm.config.WorkingPath, "key.pem")

	if err := hm.checkCertificate(); err != nil {
		return fmt.Errorf("cannot check certificate: %w", err)
	}

	return nil
}

func (hm *HiveManager) checkCertificate() error {
	_, errFileCert := os.Stat(hm.fileCertPath)
	_, errFileKey := os.Stat(hm.fileKeyPath)
	if errors.Is(errFileCert, os.ErrNotExist) || errors.Is(errFileKey, os.ErrNotExist) {
		certMan := network.NewCertificateManager()
		if err := certMan.GeneratePair(hm.fileCertPath, hm.fileKeyPath); err != nil {
			return fmt.Errorf("cannot generate certificate: %w", err)
		}
	} else if errFileCert != nil || errFileKey != nil {
		return fmt.Errorf("cannot check file existence")
	}

	return nil
}

func (hm *HiveManager) HasPathAccess(path string, currentDevice *storage.Device) *string {
	if !strings.HasPrefix(path, "/") {
		return nil
	}

	path = strings.Trim(path, "/")
	if !utils.IsPathSafe(path) {
		return nil
	}

	parts := strings.Split(path, "/")
	if len(parts) == 0 {
		return nil
	}

	deviceName := parts[0]
	if deviceName == "%CURRENT%" {
		deviceName = currentDevice.Name
	}

	device := hm.Db.FindDevice(nil, &deviceName)
	if device == nil {
		return nil
	}

	deviceSettings, err := hm.Db.GetDeviceBackupSettings(device.ID)
	if err != nil {
		return nil
	}

	if !(currentDevice.Permissions&uint(common_dto.PermReadAllDevicesContent) != 0 || deviceName == currentDevice.Name) {
		return nil
	}

	contentRoot := filepath.Clean(hm.config.ContentPath)
	result := filepath.Join(contentRoot, deviceSettings.RootFolder, strings.Join(parts[1:], "/"))
	rootPrefix := strings.TrimSuffix(contentRoot, string(os.PathSeparator)) + string(os.PathSeparator)
	if !strings.HasPrefix(result, rootPrefix) {
		return nil
	}

	return &result
}

func (hm *HiveManager) DeleteInProgressFiles() error {
	var errs []error

	root := hm.config.ContentPath
	err := filepath.WalkDir(root, func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return nil
		}
		if d.IsDir() || !strings.HasSuffix(d.Name(), ".btat") {
			return nil
		}

		if err := os.Remove(path); err != nil && !errors.Is(err, os.ErrNotExist) {
			errs = append(errs, fmt.Errorf("cannot remove %s: %w", path, err))
		}
		return nil
	})

	if err != nil {
		errs = append(errs, fmt.Errorf("walk %s: %w", root, err))
	}

	return errors.Join(errs...)
}
