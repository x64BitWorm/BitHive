package main

// cls; go run cmd/main.go --mode server

/*
#include "bridge.h"
*/
import "C"

import (
	"context"
	"encoding/json"
	"fmt"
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
	"unilib/services/run"
	"unilib/storage"
	"unilib/utils"
)

var (
	hive      *hive_manager.HiveManager
	bee       *bee_manager.BeeManager
	signupMgr *services.SignupManager

	syncState *bee_manager_models.SyncProcessingState
)

// HIVE

//export GetHiveStatus
func GetHiveStatus() *C.char {
	var result bridge.GeneralStatusOut
	result.Active = hive != nil

	if result.Active {
		result.IsWritable = utils.IsWritable(hive.GetContentPath())
	}

	jsonData, err := json.Marshal(result)
	if err != nil {
		return nil
	}

	return C.CString(string(jsonData))
}

//export HiveStart
func HiveStart(in *C.char) *C.char {
	var dto bridge.HiveStartIn

	if hive != nil {
		return C.CString("already started")
	}

	err := json.Unmarshal([]byte(C.GoString(in)), &dto)
	if err != nil {
		return C.CString(fmt.Errorf("unmarshall: %w", err).Error())
	}

	hive, err = hive_manager.NewHiveManager(&models.HiveConfig[hive_manager.ProcessorContext]{
		WorkingPath:     dto.WorkingPath,
		ContentPath:     dto.ContentPath,
		InstantPath:     dto.InstantPath,
		UploadBlocked:   dto.UploadBlocked,
		ListenInterface: dto.ListenInterface,
		ListenPort:      int16(dto.ListenPort),
		Processors: []network.Processor[hive_manager.ProcessorContext]{
			&hive_manager.Signup{},
			&hive_manager.GetBackupProfile{},
			&hive_manager.Signal{},
			&hive_manager.Ping{},
			&hive_manager.GetDiffTree{},
			&hive_manager.UploadFile{},
			&hive_manager.ListTree{},
			&hive_manager.DownloadFile{},
		},
	})
	if err != nil {
		return C.CString(fmt.Errorf("hive init: %w", err).Error())
	}

	err = hive.StartServer()
	if err != nil {
		return C.CString(fmt.Errorf("hive start: %w", err).Error())
	}

	return nil
}

//export HiveListDevices
func HiveListDevices() *C.char {
	if hive == nil {
		return C.CString("not running")
	}

	devices := hive.Db.ListDevices()
	result := bridge.HiveListDevicesOut{
		Devices: make([]storage.Device, 0, len(devices)),
	}
	for _, device := range devices {
		result.Devices = append(result.Devices, device)
	}

	jsonData, err := json.Marshal(result)
	if err != nil {
		return nil
	}

	return C.CString(string(jsonData))
}

//export HiveUpdateDeviceSettings
func HiveUpdateDeviceSettings(in *C.char) *C.char {
	var dto bridge.HiveUpdateDeviceIn

	if hive == nil {
		return C.CString("hive not running")
	}

	err := json.Unmarshal([]byte(C.GoString(in)), &dto)
	if err != nil {
		return C.CString(fmt.Errorf("unmarshall: %w", err).Error())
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
	err = hive.Db.SaveDeviceBackupSettings(dto.DeviceId, saveDeviceDto)
	if err != nil {
		return C.CString(fmt.Errorf("update backup settings: %w", err).Error())
	}

	err = hive.Db.SaveDeviceGeneralSettings(dto.DeviceId, dto.Name, common_dto.DevicePermissions(dto.Permissions))
	if err != nil {
		return C.CString(fmt.Errorf("update general settings: %w", err).Error())
	}

	return nil
}

//export HiveStop
func HiveStop() *C.char {
	if hive == nil {
		return C.CString("not running")
	}

	err := hive.StopServer()
	if err != nil {
		return C.CString(fmt.Errorf("hive stop: %w", err).Error())
	}

	hive = nil
	return nil
}

//export HiveSignoutDevice
func HiveSignoutDevice(in *C.char) *C.char {
	var dto bridge.HiveSignoutDeviceIn

	if hive == nil {
		return C.CString("hive not running")
	}

	err := json.Unmarshal([]byte(C.GoString(in)), &dto)
	if err != nil {
		return C.CString(fmt.Errorf("unmarshall: %w", err).Error())
	}

	err = hive.Db.DeleteDevice(dto.DeviceId)
	if err != nil {
		return C.CString(fmt.Errorf("deleting device: %w", err).Error())
	}

	return nil
}

//export NewDeviceStartListener
func NewDeviceStartListener(cb C.DartCallback) {
	signupMgr = services.NewSignupManager(func(token string) {
		C.invoke_callback(cb, C.CString(token))
	})
	hive.RegisterSignupCallback(signupMgr.NewRequest, time.Now().Add(time.Minute*5))
}

//export NewDevicePutInput
func NewDevicePutInput(result C.char) {
	signupMgr.ProcessRequest(result > 0)
}

//export NewDeviceStopListener
func NewDeviceStopListener() {
	signupMgr.Terminate()
	signupMgr = nil
	hive.RegisterSignupCallback(nil, time.Now())
}

// BEE

//export BeeStart
func BeeStart(in *C.char) *C.char {
	var dto bridge.BeeStartIn

	if bee != nil {
		return C.CString("already started")
	}

	err := json.Unmarshal([]byte(C.GoString(in)), &dto)
	if err != nil {
		return C.CString(fmt.Errorf("unmarshall: %w", err).Error())
	}

	bee, err = bee_manager.NewBeeManager(&models.BeeConfig{
		WorkingPath:   dto.WorkingPath,
		DownloadsPath: dto.DownloadsPath,
		Port:          int16(dto.ListenPort),
	})
	if err != nil {
		return C.CString(fmt.Errorf("bee init: %w", err).Error())
	}

	syncState = &bee_manager_models.SyncProcessingState{}
	syncState.Cond = sync.NewCond(&syncState.Mu)
	return nil
}

//export BeeStop
func BeeStop() *C.char {
	if bee == nil {
		return C.CString("not running")
	}

	bee.Stop()

	bee = nil
	return nil
}

//export BeeIsStarted
func BeeIsStarted() *C.char {
	var result bridge.GeneralStatusOut
	result.Active = bee != nil

	jsonData, err := json.Marshal(result)
	if err != nil {
		return nil
	}

	return C.CString(string(jsonData))
}

//export BeeIsHiveAdded
func BeeIsHiveAdded() *C.char {
	if bee == nil {
		return C.CString("not running")
	}

	var result bridge.GeneralStatusOut
	result.Active = bee.IsHiveAdded()

	jsonData, err := json.Marshal(result)
	if err != nil {
		return nil
	}

	return C.CString(string(jsonData))
}

//export BeeIsHostDetected
func BeeIsHostDetected(in *C.char) *C.char {
	var dto bridge.BeeIsHostDetectedIn

	err := json.Unmarshal([]byte(C.GoString(in)), &dto)
	if err != nil {
		return C.CString(fmt.Errorf("unmarshall: %w", err).Error())
	}

	if bee == nil {
		return C.CString("not running")
	}

	var result bridge.GeneralStatusOut
	result.Active = bee.DetectHostAddress(dto.Address)

	jsonData, err := json.Marshal(result)
	if err != nil {
		return nil
	}

	return C.CString(string(jsonData))
}

//export BeeConnectStartListener
func BeeConnectStartListener(cb C.DartCallback) {
	signupMgr = services.NewSignupManager(func(token string) {
		C.invoke_callback(cb, C.CString(token))
	})
	bee.RegisterSignupCallback(signupMgr.NewRequest)
}

//export BeeConnectPutInput
func BeeConnectPutInput(result C.char) {
	signupMgr.ProcessRequest(result > 0)
	signupMgr.Terminate()
	signupMgr = nil
}

//export BeeFlowSignup
func BeeFlowSignup() *C.char {
	if bee == nil {
		return C.CString("not running")
	}

	err := bee.FlowSignup()
	if err != nil {
		return C.CString(fmt.Errorf("signup: %w", err).Error())
	}

	return nil
}

//export BeeFlowGetBackupProfile
func BeeFlowGetBackupProfile() *C.char {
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
	jsonData, err := json.Marshal(result)
	if err != nil {
		return nil
	}

	return C.CString(string(jsonData))
}

//export BeeFlowSyncStart
func BeeFlowSyncStart(in *C.char) *C.char {
	var dto bridge.SyncTreeIn
	var profile *messages.DeviceBackupSettingsMsg
	var files *common_dto.OutboxFiles
	var uploadFiles bool
	var uploadedFiles []common_dto.UnifiedFileInfo
	var ctx context.Context
	var err error

	if bee == nil {
		return C.CString("not running")
	}

	err = json.Unmarshal([]byte(C.GoString(in)), &dto)
	if err != nil {
		return C.CString(fmt.Errorf("unmarshall: %w", err).Error())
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
		return C.CString(fmt.Errorf("unable to retrieve backup profile: %w", err).Error())
	}

	if dto.InstantFiles != nil {
		files, err = bee.FlowGetTypeTree(dto.InstantFiles, "instant")
		if err != nil {
			return C.CString(fmt.Errorf("unable to retrieve instant tree: %w", err).Error())
		}
		uploadFiles = true
	} else if dto.UploadDiff {
		files, err = bee.FlowGetGetDiffTree(&profile.DeviceBackupSettings)
		if err != nil {
			return C.CString(fmt.Errorf("unable to retrieve diff tree: %w", err).Error())
		}
		uploadFiles = true
	}

	if files == nil {
		if dto.DownloadFiles != nil {
			files, err = bee.FlowGetTypeTree(dto.DownloadFiles, "path")
			if err != nil {
				return C.CString(fmt.Errorf("unable to retrieve path tree: %w", err).Error())
			}
			uploadFiles = false
		} else if dto.DownloadNewerThanDays != nil {
			uploadFiles = false
			return C.CString("not implemented yet")
		}
	}

	if files == nil {
		return C.CString("nothing to do")
	}

	syncState.Mu.Lock()
	if syncState.InProgress {
		syncState.Mu.Unlock()
		return C.CString("already started")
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

//export BeeFlowSyncStatus
func BeeFlowSyncStatus() *C.char {
	var result bee_manager_models.SyncProcessingStateOut
	syncState.Mu.Lock()
	result.Progress = syncState.OutState.Progress
	if !syncState.InProgress {
		result.Result = syncState.OutState.Result
	}
	syncState.Mu.Unlock()

	jsonData, err := json.Marshal(result)
	if err != nil {
		return nil
	}

	return C.CString(string(jsonData))
}

//export BeeFlowSyncWait
func BeeFlowSyncWait() *C.char {
	syncState.Mu.Lock()
	for syncState.InProgress {
		syncState.Cond.Wait()
	}
	syncState.Mu.Unlock()

	return nil
}

//export BeeFlowSyncCancel
func BeeFlowSyncCancel() *C.char {
	syncState.Mu.Lock()
	if !syncState.InProgress {
		syncState.Mu.Unlock()
		return C.CString("already stopped")
	}
	syncState.Mu.Unlock()

	syncState.SyncFlowCancel()
	return nil
}

//export BeeListTree
func BeeListTree(in *C.char) *C.char {
	var dto bridge.BeeListTreeIn

	err := json.Unmarshal([]byte(C.GoString(in)), &dto)
	if err != nil {
		return C.CString(fmt.Errorf("unmarshall: %w", err).Error())
	}

	if bee == nil {
		return C.CString("not running")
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

	jsonData, err := json.Marshal(result)
	if err != nil {
		return nil
	}

	return C.CString(string(jsonData))
}

// CONSOLE
func main() {
	run.ConsoleWrapper()
}
