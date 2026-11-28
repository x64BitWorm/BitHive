package commands_facade

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"io/fs"
	"path/filepath"
	"strings"
	"sync"
	"time"
	"unilib/models"
	bee_manager_models "unilib/models/bee_manager"
	"unilib/models/bridge"
	"unilib/models/common_dto"
	"unilib/models/messages"
	"unilib/network"
	"unilib/services"
	"unilib/services/bee_manager"
	"unilib/services/hive_manager"
	"unilib/storage"
	"unilib/utils"
)

// HIVE

func GetHiveContentStatus() (*bridge.ContentStatusOut, error) {
	if hive == nil {
		return nil, errors.New("hive not started")
	}

	contentPath := hive.GetContentPath()

	var totalSize int64
	var fileCount int

	err := filepath.WalkDir(contentPath, func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}

		if !d.IsDir() {
			info, err := d.Info()
			if err != nil {
				return err
			}
			totalSize += info.Size()
			fileCount++
		}

		return nil
	})

	if err != nil {
		return nil, err
	}

	return &bridge.ContentStatusOut{
		ContentSize:  totalSize,
		ContentFiles: fileCount,
	}, nil
}

func GetHiveStatus() bridge.GeneralStatusOut {
	var result bridge.GeneralStatusOut
	result.Active = hive != nil

	if result.Active {
		result.IsWritable = utils.IsWritable(hive.GetContentPath())
	}

	return result
}

func HiveStart(dto bridge.HiveStartIn) error {
	if hive != nil {
		return errors.New("already started")
	}

	var err error
	hive, err = hive_manager.NewHiveManager(&models.HiveConfig[hive_manager.ProcessorContext]{
		WorkingPath:       dto.WorkingPath,
		ContentPath:       dto.ContentPath,
		BackupContentPath: dto.BackupContentPath,
		InstantPath:       dto.InstantPath,
		UploadBlocked:     dto.UploadBlocked,
		ListenInterface:   dto.ListenInterface,
		ListenPort:        int16(dto.ListenPort),
		DisableUdpBeacon:  dto.DisableUdpBeacon,
		Processors: []network.Processor[hive_manager.ProcessorContext]{
			&hive_manager.Signup{},
			&hive_manager.GetBackupProfile{},
			&hive_manager.Signal{},
			&hive_manager.Ping{},
			&hive_manager.GetDiffTree{},
			&hive_manager.UploadFile{},
			&hive_manager.ListTree{},
			&hive_manager.DownloadFile{},
			&hive_manager.GetThumbnails{},
		},
	})
	if err != nil {
		return fmt.Errorf("hive init: %w", err)
	}

	err = hive.StartServer()
	if err != nil {
		hive = nil
		return fmt.Errorf("hive start: %w", err)
	}

	return nil
}

func HiveListDevices() (*bridge.HiveListDevicesOut, error) {
	if hive == nil {
		return nil, errors.New("not running")
	}

	devices := hive.Db.ListDevices()
	result := bridge.HiveListDevicesOut{
		Devices: make([]storage.Device, 0, len(devices)),
	}
	for _, device := range devices {
		result.Devices = append(result.Devices, device)
	}

	return &result, nil
}

func HiveUpdateDeviceSettings(dto bridge.HiveUpdateDeviceIn) error {
	if hive == nil {
		return errors.New("hive not running")
	}

	saveDeviceDto := &common_dto.DeviceBackupSettings{
		RootFolder:   dto.Settings.RootFolder,
		BackupPeriod: dto.Settings.BackupPeriod,
		BackupPaths:  make([]common_dto.BackupSettingsRule, len(dto.Settings.BackupPaths)),
	}
	for i, p := range dto.Settings.BackupPaths {
		saveDeviceDto.BackupPaths[i] = common_dto.BackupSettingsRule{
			Dir: p.Dir,
			BindPath: common_dto.BindPath{
				Type:  p.Type,
				Value: p.Value,
			},
		}
	}
	err := hive.Db.SaveDeviceBackupSettings(dto.DeviceId, saveDeviceDto)
	if err != nil {
		return fmt.Errorf("update backup settings: %w", err)
	}

	err = hive.Db.SaveDeviceGeneralSettings(dto.DeviceId, dto.Name, common_dto.DevicePermissions(dto.Permissions))
	if err != nil {
		return fmt.Errorf("update general settings: %w", err)
	}

	return nil
}

func HiveStop() error {
	if hive == nil {
		return errors.New("not running")
	}

	err := hive.StopServer()
	if err != nil {
		return fmt.Errorf("hive stop: %w", err)
	}

	hive = nil
	return nil
}

func HiveSignoutDevice(dto bridge.HiveSignoutDeviceIn) error {
	if hive == nil {
		return errors.New("hive not running")
	}

	err := hive.Db.DeleteDevice(dto.DeviceId)
	if err != nil {
		return fmt.Errorf("deleting device: %w", err)
	}

	return nil
}

func HiveCleanCommand(inProgressFiles bool) error {
	if hive == nil {
		return errors.New("hive not running")
	}

	if inProgressFiles {
		if err := hive.DeleteInProgressFiles(); err != nil {
			return fmt.Errorf("in progress files: %w", err)
		}
	}

	return nil
}

func NewDeviceStartListener(cb func(token string, remoteIP string)) {
	signupMgr = services.NewSignupManager(func(args []any) {
		token, ok1 := args[0].(string)
		remoteIP, ok2 := args[1].(string)

		if ok1 && ok2 {
			cb(token, remoteIP)
		}
	})
	hive.RegisterSignupCallback(signupMgr.NewRequest, time.Now().Add(time.Minute*5))
}

func NewDevicePutInput(result bool) {
	signupMgr.ProcessRequest(result)
}

func NewDeviceStopListener() {
	signupMgr.Terminate()
	signupMgr = nil
	hive.RegisterSignupCallback(nil, time.Now())
}

// BEE

func BeeStart(dto bridge.BeeStartIn) error {
	if bee != nil {
		return errors.New("already started")
	}

	var err error
	bee, err = bee_manager.NewBeeManager(&models.BeeConfig{
		WorkingPath:    dto.WorkingPath,
		DownloadsPath:  dto.DownloadsPath,
		EncryptWithKey: dto.EncryptWithKey,
		Port:           int16(dto.ListenPort),
	})
	if err != nil {
		return fmt.Errorf("bee init: %w", err)
	}

	syncState = &bee_manager_models.SyncProcessingState{}
	syncState.Cond = sync.NewCond(&syncState.Mu)
	return nil
}

func BeeStop() error {
	if bee == nil {
		return errors.New("not running")
	}

	bee.Stop()
	bee = nil
	return nil
}

func BeeIsStarted() bridge.GeneralStatusOut {
	var result bridge.GeneralStatusOut
	result.Active = bee != nil

	return result
}

func BeeIsHiveAdded() (*bridge.GeneralStatusOut, error) {
	if bee == nil {
		return nil, errors.New("not running")
	}

	var result bridge.GeneralStatusOut
	result.Active = bee.IsHiveAdded()

	return &result, nil
}

func BeeIsHostDetected(dto bridge.BeeIsHostDetectedIn) (*bridge.GeneralStatusOut, error) {
	if bee == nil {
		return nil, errors.New("not running")
	}

	var result bridge.GeneralStatusOut
	result.Active = bee.DetectHostAddress(dto.Address)

	return &result, nil
}

func BeeConnectStartListener(cb func(token string)) {
	signupMgr = services.NewSignupManager(func(args []any) {
		token, ok1 := args[0].(string)

		if ok1 {
			cb(token)
		}
	})
	bee.RegisterSignupCallback(signupMgr.NewRequest)
}

func BeeConnectPutInput(result bool) {
	signupMgr.ProcessRequest(result)
	signupMgr.Terminate()
	signupMgr = nil
}

func BeeFlowSignup() error {
	if bee == nil {
		return errors.New("not running")
	}

	err := bee.FlowSignup()
	if err != nil {
		return fmt.Errorf("signup: %w", err)
	}

	return nil
}

func BeeFlowGetBackupProfile() bridge.GetBackupProfileOut {
	var result bridge.GetBackupProfileOut
	var profile *messages.DeviceBackupSettingsMsg
	var err error

	if bee == nil {
		result.Error = utils.Ptr("not running")
		goto BeeGetBackupProfileExit
	}

	profile, err = bee.FlowGetBackupProfile(true)
	if err != nil {
		result.Error = utils.Ptr(err.Error())
	} else {
		result.RootFolder = profile.RootFolder
		result.BackupPeriod = profile.BackupPeriod
		result.BackupPaths = make([]bridge.BackupSettingsRuleOut, len(profile.BackupPaths))
		for i, path := range profile.BackupPaths {
			result.BackupPaths[i] = bridge.BackupSettingsRuleOut{
				Dir:   path.Dir,
				Type:  path.Type,
				Value: path.Value,
			}
		}
		result.UploadBlocked = profile.UploadBlocked
	}

BeeGetBackupProfileExit:
	return result
}

func BeeFlowSyncStart(dto bridge.SyncTreeIn) error {
	var profile *messages.DeviceBackupSettingsMsg
	var files *common_dto.OutboxFiles
	var uploadFiles bool
	var uploadedFiles []common_dto.UnifiedFileInfo
	var ctx context.Context
	var err error

	if bee == nil {
		return errors.New("not running")
	}

	notifyFunc := func(message bridge.SyncStatusMessage) {
		syncState.Mu.Lock()
		syncState.OutState.Progress.Files = message.Files
		syncState.OutState.Progress.FilesTotal = message.FilesTotal
		syncState.OutState.Progress.Size = message.Size
		syncState.Mu.Unlock()
	}

	profile, err = bee.FlowGetBackupProfile(true)
	if err != nil {
		return fmt.Errorf("unable to retrieve backup profile: %w", err)
	}

	if dto.InstantFiles != nil {
		files, err = bee.FlowGetTypeTree(dto.InstantFiles, "instant")
		if err != nil {
			return fmt.Errorf("unable to retrieve instant tree: %w", err)
		}
		uploadFiles = true
	} else if dto.UploadDiff {
		files, err = bee.FlowGetGetDiffTree(&profile.DeviceBackupSettings, common_dto.DiffTreeParams{
			FromHiveToBee: false,
		})
		if err != nil {
			return fmt.Errorf("unable to retrieve diff tree: %w", err)
		}
		uploadFiles = true
	}

	if files == nil {
		if dto.DownloadFiles != nil {
			files, err = bee.FlowGetTypeTree(dto.DownloadFiles, "path")
			if err != nil {
				return fmt.Errorf("unable to retrieve path tree: %w", err)
			}
			uploadFiles = false
		} else if dto.DownloadNewerThanDays != nil {
			filesRaw, err := bee.FlowGetGetDiffTree(&profile.DeviceBackupSettings, common_dto.DiffTreeParams{
				FromHiveToBee:          true,
				HiveFilesNewerThanDays: dto.DownloadNewerThanDays,
			})
			if err != nil {
				return fmt.Errorf("unable to retrieve diff tree: %w", err)
			}
			files = &common_dto.OutboxFiles{
				Files: make([]common_dto.UnifiedFile, 0),
			}
			for _, file := range filesRaw.Files {
				p := profile.DeviceBackupSettings.ToDownloadPath(file.Type, file.Value)
				if p == nil {
					continue
				}
				files.Files = append(files.Files, common_dto.UnifiedFile{
					Type:  "path",
					Value: *p,
				})
			}
			uploadFiles = false
		}
	}

	if files == nil {
		return errors.New("nothing to do")
	}

	syncState.Mu.Lock()
	if syncState.InProgress {
		syncState.Mu.Unlock()
		return errors.New("already started")
	}
	syncState.InProgress = true
	syncState.Mu.Unlock()

	ctx, syncState.SyncFlowCancel = context.WithDeadline(context.Background(), time.Now().Add(time.Duration(dto.DeadlineSeconds)*time.Second))
	syncState.OutState.Progress = &bridge.SyncStatusMessage{}
	syncState.OutState.Result = &bridge.SyncTreeOut{}
	go func() {
		if uploadFiles {
			uploadedFiles, err = bee.FlowUploadFiles(ctx, files.Files, notifyFunc)
		} else {
			uploadedFiles, err = bee.FlowDownloadFiles(ctx, files.Files, notifyFunc)
		}

		syncState.Mu.Lock()
		if err != nil {
			syncState.OutState.Result.ErrorOut = bridge.ErrorOut{
				Error: utils.Ptr(fmt.Errorf("error while uploading files: %w", err).Error()),
			}
		}
		if uploadedFiles != nil {
			syncState.OutState.Result.FilesLeft = max(0, len(files.Files)-len(uploadedFiles))
			syncState.OutState.Result.Files = make([]bridge.SyncTreeFileOut, len(uploadedFiles))
			for i, file := range uploadedFiles {
				syncState.OutState.Result.Files[i] = bridge.SyncTreeFileOut{
					Size:  file.Size,
					Type:  file.Type,
					Value: file.Value,
				}
			}
		}
		syncState.SyncFlowCancel()
		syncState.SyncFlowCancel = nil
		syncState.InProgress = false
		syncState.Cond.Broadcast()
		syncState.Mu.Unlock()
	}()

	return nil
}

func BeeFlowSyncStatus() bee_manager_models.SyncProcessingStateOut {
	var result bee_manager_models.SyncProcessingStateOut
	syncState.Mu.Lock()
	result.Progress = syncState.OutState.Progress
	if !syncState.InProgress {
		result.Result = syncState.OutState.Result
	}
	syncState.Mu.Unlock()

	return result
}

func BeeFlowSyncWait() error {
	syncState.Mu.Lock()
	for syncState.InProgress {
		syncState.Cond.Wait()
	}
	syncState.Mu.Unlock()

	return nil
}

func BeeFlowSyncCancel() error {
	syncState.Mu.Lock()
	if !syncState.InProgress {
		syncState.Mu.Unlock()
		return errors.New("already stopped")
	}
	syncState.Mu.Unlock()

	syncState.SyncFlowCancel()
	return nil
}

func BeeListTree(dto bridge.BeeListTreeIn) (*bridge.BeeListTreeOut, error) {
	if bee == nil {
		return nil, errors.New("not running")
	}

	result := bridge.BeeListTreeOut{
		Path: dto.Path,
	}
	entries, err := bee.FlowListTree(&common_dto.ListTreeRequest{
		Path: dto.Path,
	})

	if err != nil {
		result.Error = utils.Ptr(err.Error())
	} else {
		result.BeePath = entries.BeePath
		result.Entries = make([]bridge.TreeEntry, len(entries.Entries))
		for i, entry := range entries.Entries {
			result.Entries[i] = bridge.TreeEntry{
				Name:      entry.Name,
				Size:      entry.Size,
				IsDir:     entry.IsDir,
				CreatedAt: entry.CreatedAt,
			}
		}
	}

	return &result, nil
}

func BeeKeysCommand(dto bridge.BeeKeysCommandIn) *bridge.BeeKeysCommandOut {
	result := bridge.BeeKeysCommandOut{}

	if bee == nil {
		result.Error = utils.Ptr("not running")
		return &result
	}

	switch dto.Command {
	case "list":
		keys := bee.Db.ListKeys()
		if keys == nil {
			result.Error = utils.Ptr("cannot get keys list")
			return &result
		}
		result.Keys = make([]bridge.BeeKeyPair, 0, len(keys))
		for id, v := range keys {
			value := hex.EncodeToString(v.Value)
			result.Keys = append(result.Keys, bridge.BeeKeyPair{
				Id:        id,
				Value:     value,
				CreatedAt: &v.CreatedAt,
			})
		}
	case "add":
		id := strings.ToLower(strings.TrimSpace(dto.Id))
		value := dto.Value
		if id == "" {
			idBytes := make([]byte, 4)
			_, err := rand.Read(idBytes)
			if err != nil {
				result.Error = utils.Ptr("ID: cannot generate")
				return &result
			}
			id = hex.EncodeToString(idBytes)
		}
		if value == "" {
			valueBytes := make([]byte, 32)
			_, err := rand.Read(valueBytes)
			if err != nil {
				result.Error = utils.Ptr("VALUE: cannot generate")
				return &result
			}
			value = hex.EncodeToString(valueBytes)
		}

		bytes, err := hex.DecodeString(id)
		if err != nil {
			result.Error = utils.Ptr("ID: cannot decode")
			return &result
		}
		if len(bytes) != 4 {
			result.Error = utils.Ptr("ID: 4 bytes required (for example ff442233)")
			return &result
		}
		bytes, err = hex.DecodeString(value)
		if err != nil {
			result.Error = utils.Ptr("VALUE: cannot decode")
			return &result
		}
		if len(bytes) != 32 {
			result.Error = utils.Ptr("VALUE: 32 bytes required")
			return &result
		}

		if err := bee.Db.KeyAdd(id, value); err != nil {
			result.Error = utils.Ptr(err.Error())
			return &result
		}
	case "remove":
		if err := bee.Db.KeyRemove(strings.ToLower(strings.TrimSpace(dto.Id))); err != nil {
			result.Error = utils.Ptr(err.Error())
			return &result
		}
	default:
		result.Error = utils.Ptr("unknown command")
		return &result
	}

	return &result
}

func BeeGetThumbnails(dto bridge.BeeGetThumbnailsIn) bridge.BeeGetThumbnailsOut {
	var result bridge.BeeGetThumbnailsOut

	if bee == nil {
		return result
	}

	result.Thumbnails, _ = bee.FlowGetThumbnails(dto.Path, dto.Files)
	return result
}
