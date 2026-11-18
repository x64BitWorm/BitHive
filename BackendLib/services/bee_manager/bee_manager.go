package bee_manager

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	fp "path/filepath"
	"strings"
	"unilib/models"
	mbm "unilib/models/bee_manager"
	"unilib/models/common_dto"
	"unilib/models/messages"
	"unilib/network"
	"unilib/services"
	"unilib/services/encryption"
	"unilib/storage"
	"unilib/utils"
)

type BeeManager struct {
	config *models.BeeConfig

	fileCertPath    string
	Db              *storage.BeeStorage
	fileTreeManager *services.FileTreeManager
	ctx             context.Context
	ctxCancel       context.CancelFunc

	findAgent *network.UdpAgent
	encryptor *encryption.EncryptManager

	hiveAddress    *string
	signupCallback func(token string) bool
	signalCallback func(signal messages.Signal)
}

func NewBeeManager(config *models.BeeConfig) (*BeeManager, error) {
	if config == nil {
		return nil, errors.New("unable to initialize BeeManager without config")
	}

	if err := config.Validate(); err != nil {
		return nil, fmt.Errorf("wrong BeeManager config: %w", err)
	}

	ctx, cancel := context.WithCancel(context.Background())
	sqliteStorage := storage.NewBeeStorage(fp.Join(config.WorkingPath, "sqlite.db"))
	return &BeeManager{
		config:          config,
		fileCertPath:    fp.Join(config.WorkingPath, "cert.pem"),
		Db:              sqliteStorage,
		fileTreeManager: services.NewFileTreeManager(),
		ctx:             ctx,
		ctxCancel:       cancel,

		findAgent: network.NewUdpAgent(config.Port),
		encryptor: encryption.NewEncryptManager(config.EncryptWithKey, sqliteStorage),
	}, nil
}

func (bm *BeeManager) IsHiveAdded() bool {
	if _, err := os.Stat(bm.fileCertPath); err == nil {
		return true
	}

	return false
}

func (bm *BeeManager) RegisterSignupCallback(callback func(args []any) bool) {
	bm.signupCallback = func(token string) bool {
		return callback([]any{token})
	}
}

func (bm *BeeManager) RegisterSignalCallback(callback func(signal messages.Signal)) {
	firstRun := bm.signalCallback == nil
	bm.signalCallback = callback
	if firstRun {
		go bm.connectSignalPipe()
	}
}

func (bm *BeeManager) DetectHostAddress(forceAddress *string) bool {
	if forceAddress != nil {
		if bm.tryPing(fmt.Sprintf("%s:%d", *forceAddress, bm.config.Port)) {
			bm.hiveAddress = utils.Ptr(fmt.Sprintf("%s:%d", *forceAddress, bm.config.Port))
			return true
		}

		return false
	}

	if hiveAddress, ok := bm.Db.GetSetting(mbm.SettingHiveAddress); ok {
		if bm.tryPing(fmt.Sprintf("%s:%d", hiveAddress, bm.config.Port)) {
			bm.hiveAddress = utils.Ptr(fmt.Sprintf("%s:%d", hiveAddress, bm.config.Port))
			return true
		}
	}

	if hiveAddress, err := bm.findAgent.FindEndpoint("BitHive"); err == nil {
		bm.hiveAddress = utils.Ptr(fmt.Sprintf("%s:%d", hiveAddress, bm.config.Port))
		return true
	}

	return false
}

func (bm *BeeManager) connectSignalPipe() error {
	cw, err := bm.createAuthClient("Signal")
	if err != nil {
		return fmt.Errorf("cannot init client: %w", err)
	}
	defer cw.Close()

	msgPipe := make(chan messages.Message)
	go func() {
		for {
			msg, err := cw.Read(60*60, messages.MsgTypeSignal)
			if err != nil {
				bm.ctxCancel()
				break
			}
			msgPipe <- msg
		}
	}()

loop:
	for {
		select {
		case <-bm.ctx.Done():
			break loop
		case msg, ok := <-msgPipe:
			if !ok {
				break loop
			}
			switch m := msg.(type) {
			case *messages.Signal:
				bm.signalCallback(*m)
			}
		}
	}

	return nil
}

func (bm *BeeManager) Stop() {
	bm.ctxCancel()
}

func (bm *BeeManager) tryPing(address string) bool {
	client := network.NewTlsClient(bm.fileCertPath)
	conn, _, err := client.Connect(address, true)
	if err != nil {
		return false
	}
	defer conn.Close()
	cw := network.NewConnWrapper(&conn, bm.buildConnWrapperHandlers())

	err = cw.Write(1, &messages.InitialHello{
		ProcessorSlug: "Ping",
	})
	if err != nil {
		return false
	}

	msg, err := cw.Read(1, messages.MsgTypeStatusFlag)
	if err != nil {
		return false
	}
	switch m := msg.(type) {
	case *messages.StatusFlag:
		if m.Status != messages.StatusSuccess {
			return false
		}
	default:
		return false
	}

	return true
}

func (bm *BeeManager) createAuthClient(processorSlug string) (*network.ConnWrapper, error) {
	if bm.hiveAddress == nil {
		return nil, fmt.Errorf("hive address not specified")
	}
	client := network.NewTlsClient(bm.fileCertPath)
	conn, _, err := client.Connect(*bm.hiveAddress, false)
	if err != nil {
		return nil, fmt.Errorf("cannot init client: %w", err)
	}
	cw := network.NewConnWrapper(&conn, bm.buildConnWrapperHandlers())
	if cw == nil {
		return nil, fmt.Errorf("cannot build connection wrapper")
	}

	if token, ok := bm.Db.GetSetting(mbm.SettingToken); ok {
		err = cw.Write(1, &messages.InitialHello{
			ProcessorSlug: processorSlug,
			Fields: map[string]string{
				"TOKEN": token,
			},
		})
		if err != nil {
			return nil, fmt.Errorf("cannot send initialHello: %w", err)
		}
	} else {
		return nil, fmt.Errorf("token not found in db")
	}

	return cw, nil
}

func (bm *BeeManager) GetOutputFilePath(file common_dto.UnifiedFile, profile *messages.DeviceBackupSettingsMsg) *string {
	if !strings.HasPrefix(file.Value, "/") {
		return nil
	}

	path := strings.Trim(file.Value, "/")
	parts := strings.Split(path, "/")
	if len(parts) < 2 {
		return nil
	}

	for _, part := range parts {
		if part == "." || part == ".." {
			return nil
		}
	}

	var rule *common_dto.BackupSettingsRule
	if file.Type == "path" {
		for _, bind := range profile.BackupPaths {
			if bind.Dir == parts[1] {
				rule = &bind
				break
			}
		}
		if rule == nil {
			return utils.Ptr(filepath.Join(bm.config.DownloadsPath, strings.Join(parts[2:], "/")))
		}

		ruleBase := rule.GetAbsolutePath()
		if ruleBase == nil {
			return nil
		}

		return utils.Ptr(filepath.Join(*ruleBase, strings.Join(parts[2:], "/")))
	}

	for _, bind := range profile.BackupPaths {
		if bind.Type == file.Type {
			rule = &bind
			break
		}
	}
	if rule == nil {
		return nil
	}

	ruleBase := rule.GetAbsolutePath()
	if ruleBase == nil {
		return nil
	}

	return utils.Ptr(filepath.Join(*ruleBase, file.Value))
}

func (hm *BeeManager) buildConnWrapperHandlers() []messages.Message {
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
