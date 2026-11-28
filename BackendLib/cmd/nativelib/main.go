package main

/*
#include <stdlib.h>
#include "bridge.h"
*/
import "C"

import (
	"encoding/json"
	"fmt"
	"unilib/models/bridge"
	"unilib/services/commands_facade"
	"unilib/services/run"
	"unsafe"
)

// HIVE

//export GetHiveStatus
func GetHiveStatus() *C.char {
	result := commands_facade.GetHiveStatus()
	return ToNativeJson(result)
}

//export HiveStart
func HiveStart(in *C.char) *C.char {
	dto := FromNativeJson[bridge.HiveStartIn](in)
	if dto == nil {
		return C.CString("unmarshall error")
	}

	err := commands_facade.HiveStart(*dto)
	if err != nil {
		return C.CString(fmt.Errorf("hive start: %w", err).Error())
	}

	return nil
}

//export HiveListDevices
func HiveListDevices() *C.char {
	result, err := commands_facade.HiveListDevices()
	if err != nil {
		return C.CString(fmt.Errorf("list devices: %w", err).Error())
	}

	return ToNativeJson(*result)
}

//export HiveUpdateDeviceSettings
func HiveUpdateDeviceSettings(in *C.char) *C.char {
	dto := FromNativeJson[bridge.HiveUpdateDeviceIn](in)
	if dto == nil {
		return C.CString("unmarshall error")
	}

	err := commands_facade.HiveUpdateDeviceSettings(*dto)
	if err != nil {
		return C.CString(fmt.Errorf("update device settings: %w", err).Error())
	}

	return nil
}

//export HiveStop
func HiveStop() *C.char {
	err := commands_facade.HiveStop()
	if err != nil {
		return C.CString(fmt.Errorf("hive stop: %w", err).Error())
	}

	return nil
}

//export HiveSignoutDevice
func HiveSignoutDevice(in *C.char) *C.char {
	dto := FromNativeJson[bridge.HiveSignoutDeviceIn](in)
	if dto == nil {
		return C.CString("unmarshall error")
	}

	err := commands_facade.HiveSignoutDevice(*dto)
	if err != nil {
		return C.CString(fmt.Errorf("deleting device: %w", err).Error())
	}

	return nil
}

//export HiveCleanCommand
func HiveCleanCommand(in *C.char) *C.char {
	dto := FromNativeJson[bridge.HiveCleanCommandIn](in)
	if dto == nil {
		return C.CString("unmarshall error")
	}

	err := commands_facade.HiveCleanCommand(dto.InProgressFiles)
	if err != nil {
		return C.CString(fmt.Errorf("clean error: %w", err).Error())
	}

	return nil
}

//export NewDeviceStartListener
func NewDeviceStartListener(cb C.DartCallback) {
	commands_facade.NewDeviceStartListener(func(token string, remoteIP string) {
		C.invoke_callback(cb, ToNativeJson(bridge.NewDeviceStartListenerOut{
			Token: token,
			BeeIP: remoteIP,
		}))
	})
}

//export NewDevicePutInput
func NewDevicePutInput(result C.char) {
	commands_facade.NewDevicePutInput(result > 0)
}

//export NewDeviceStopListener
func NewDeviceStopListener() {
	commands_facade.NewDeviceStopListener()
}

// BEE

//export BeeStart
func BeeStart(in *C.char) *C.char {
	dto := FromNativeJson[bridge.BeeStartIn](in)
	if dto == nil {
		return C.CString("unmarshall error")
	}

	err := commands_facade.BeeStart(*dto)
	if err != nil {
		return C.CString(fmt.Errorf("bee init: %w", err).Error())
	}

	return nil
}

//export BeeStop
func BeeStop() *C.char {
	err := commands_facade.BeeStop()
	if err != nil {
		return C.CString(fmt.Errorf("bee stop: %w", err).Error())
	}

	return nil
}

//export BeeIsStarted
func BeeIsStarted() *C.char {
	result := commands_facade.BeeIsStarted()
	return ToNativeJson(result)
}

//export BeeIsHiveAdded
func BeeIsHiveAdded() *C.char {
	result, err := commands_facade.BeeIsHiveAdded()
	if err != nil {
		return C.CString(fmt.Errorf("is hive added: %w", err).Error())
	}

	return ToNativeJson(*result)
}

//export BeeIsHostDetected
func BeeIsHostDetected(in *C.char) *C.char {
	dto := FromNativeJson[bridge.BeeIsHostDetectedIn](in)
	if dto == nil {
		return C.CString("unmarshall error")
	}

	result, err := commands_facade.BeeIsHostDetected(*dto)
	if err != nil {
		return C.CString(fmt.Errorf("is hive detected: %w", err).Error())
	}

	return ToNativeJson(*result)
}

//export BeeConnectStartListener
func BeeConnectStartListener(cb C.DartCallback) {
	commands_facade.BeeConnectStartListener(func(token string) {
		C.invoke_callback(cb, C.CString(token))
	})
}

//export BeeConnectPutInput
func BeeConnectPutInput(result C.char) {
	commands_facade.BeeConnectPutInput(result > 0)
}

//export BeeFlowSignup
func BeeFlowSignup() *C.char {
	err := commands_facade.BeeFlowSignup()
	if err != nil {
		return C.CString(fmt.Errorf("flow signup: %w", err).Error())
	}

	return nil
}

//export BeeFlowGetBackupProfile
func BeeFlowGetBackupProfile() *C.char {
	result := commands_facade.BeeFlowGetBackupProfile()
	return ToNativeJson(result)
}

//export BeeFlowSyncStart
func BeeFlowSyncStart(in *C.char) *C.char {
	dto := FromNativeJson[bridge.SyncTreeIn](in)
	if dto == nil {
		return C.CString("unmarshall error")
	}

	err := commands_facade.BeeFlowSyncStart(*dto)
	if err != nil {
		return C.CString(fmt.Errorf("flow sync start: %w", err).Error())
	}

	return nil
}

//export BeeFlowSyncStatus
func BeeFlowSyncStatus() *C.char {
	result := commands_facade.BeeFlowSyncStatus()
	return ToNativeJson(result)
}

//export BeeFlowSyncWait
func BeeFlowSyncWait() *C.char {
	err := commands_facade.BeeFlowSyncWait()
	if err != nil {
		return C.CString(fmt.Errorf("flow sync wait: %w", err).Error())
	}

	return nil
}

//export BeeFlowSyncCancel
func BeeFlowSyncCancel() *C.char {
	err := commands_facade.BeeFlowSyncCancel()
	if err != nil {
		return C.CString(fmt.Errorf("flow sync cancel: %w", err).Error())
	}

	return nil
}

//export BeeListTree
func BeeListTree(in *C.char) *C.char {
	dto := FromNativeJson[bridge.BeeListTreeIn](in)
	if dto == nil {
		return C.CString("unmarshall error")
	}

	result, err := commands_facade.BeeListTree(*dto)
	if err != nil {
		return C.CString(fmt.Errorf("list tree: %w", err).Error())
	}

	return ToNativeJson(*result)
}

//export BeeKeysCommand
func BeeKeysCommand(in *C.char) *C.char {
	dto := FromNativeJson[bridge.BeeKeysCommandIn](in)
	if dto == nil {
		return C.CString("unmarshall error")
	}

	result := commands_facade.BeeKeysCommand(*dto)
	return ToNativeJson(*result)
}

//export BeeGetThumbnails
func BeeGetThumbnails(in *C.char) *C.char {
	dto := FromNativeJson[bridge.BeeGetThumbnailsIn](in)
	if dto == nil {
		return C.CString("unmarshall error")
	}

	result := commands_facade.BeeGetThumbnails(*dto)
	return ToNativeJson(result)
}

// FreeString releases a string that was returned to the caller by this library.
//
//export FreeString
func FreeString(str *C.char) {
	C.free(unsafe.Pointer(str))
}

func ToNativeJson[T any](result T) *C.char {
	jsonData, err := json.Marshal(result)
	if err != nil {
		return nil
	}

	return C.CString(string(jsonData))
}

func FromNativeJson[T any](in *C.char) *T {
	var dto T

	err := json.Unmarshal([]byte(C.GoString(in)), &dto)
	if err != nil {
		return nil
	}

	return &dto
}

// CONSOLE
func main() {
	run.ConsoleWrapper()
}
