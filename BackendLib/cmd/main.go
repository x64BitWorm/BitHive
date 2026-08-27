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
	"time"
	"unilib/models"
	"unilib/models/bridge"
	"unilib/models/common_dto"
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
)

// HIVE

//export GetHiveStatus
func GetHiveStatus() *C.char {
	var result bridge.GeneralStatusOut
	result.Active = hive != nil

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
		ListenInterface: dto.ListenInterface,
		ListenPort:      int16(dto.ListenPort),
		Processors: []network.Processor[hive_manager.ProcessorContext]{
			&hive_manager.Signup{},
			&hive_manager.GetBackupProfile{},
			&hive_manager.Signal{},
			&hive_manager.Ping{},
			&hive_manager.GetDiffTree{},
			&hive_manager.UploadFile{},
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
		return C.CString(fmt.Errorf("update settings: %w", err).Error())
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
		WorkingPath: dto.WorkingPath,
		Port:        int16(dto.ListenPort),
	})
	if err != nil {
		return C.CString(fmt.Errorf("bee init: %w", err).Error())
	}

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
func BeeIsHostDetected() *C.char {
	if bee == nil {
		return C.CString("not running")
	}

	var result bridge.GeneralStatusOut
	result.Active = bee.DetectHostAddress()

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

	go bee.FlowSignup()

	return nil
}

//export BeeFlowGetBackupProfile
func BeeFlowGetBackupProfile() *C.char {
	var result bridge.GetBackupProfileOut
	var profile *common_dto.DeviceBackupSettings
	var err error

	if bee == nil {
		result.Error = utils.Ptr("not running")
		goto BeeGetBackupProfileExit
	}

	profile, err = bee.FlowGetBackupProfile()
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
	}

BeeGetBackupProfileExit:
	jsonData, err := json.Marshal(result)
	if err != nil {
		return nil
	}

	return C.CString(string(jsonData))
}

//export BeeFlowSyncTree
func BeeFlowSyncTree(in *C.char) *C.char {
	var dto bridge.SyncTreeIn
	var result bridge.SyncTreeOut
	var profile *common_dto.DeviceBackupSettings
	var outboxFiles *common_dto.OutboxFiles
	var uploadedFiles []common_dto.UnifiedFileInfo
	var ctx context.Context
	var cancel context.CancelFunc
	var err error

	if bee == nil {
		result.Error = utils.Ptr("not running")
		goto BeeSyncTreeExit
	}

	err = json.Unmarshal([]byte(C.GoString(in)), &dto)
	if err != nil {
		result.Error = utils.Ptr(fmt.Errorf("unmarshall: %w", err).Error())
		goto BeeSyncTreeExit
	}

	profile, err = bee.FlowGetBackupProfile()
	if err != nil {
		result.Error = utils.Ptr(fmt.Errorf("unable to retrieve backup profile: %w", err).Error())
		goto BeeSyncTreeExit
	}

	outboxFiles, err = bee.FlowGetGetDiffTree(profile)
	if err != nil {
		result.Error = utils.Ptr(fmt.Errorf("unable to retrieve diff tree: %w", err).Error())
		goto BeeSyncTreeExit
	}

	ctx, cancel = context.WithDeadline(context.Background(), time.Now().Add(time.Duration(dto.DeadlineSeconds)*time.Second))
	uploadedFiles, err = bee.FlowUploadFiles(ctx, outboxFiles.Files)
	if err != nil {
		result.Error = utils.Ptr(fmt.Errorf("error while uploading files: %w", err).Error())
	}
	if uploadedFiles != nil {
		result.FilesLeft = max(0, len(outboxFiles.Files)-len(uploadedFiles))
		result.Files = make([]bridge.SyncTreeFileOut, len(uploadedFiles))
		for i, file := range uploadedFiles {
			result.Files[i] = bridge.SyncTreeFileOut{
				Size:  file.Size,
				Type:  file.Type,
				Value: file.Value,
			}
		}
	}
	cancel()

BeeSyncTreeExit:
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
