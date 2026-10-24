package main

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"strconv"
	"time"
	"unilib/models"
	"unilib/models/bridge"
	"unilib/services/commands_facade"
	"unilib/storage"
	"unilib/utils"
)

var (
	cfg models.ToolConfig
	srv *http.Server

	signupStarted  bool
	signupToken    *string
	signupRemoteIP *string
)

func commandUpdate(args []string) bridge.CommandOut {
	if len(args) != 4 {
		return fromError(errors.New("DeviceId, Name, Permissions, BackupSettings required"))
	}

	deviceId, err := strconv.Atoi(args[0])
	if err != nil {
		return fromError(errors.New("deviceId is not number"))
	}

	name := args[1]
	if len(name) == 0 {
		return fromError(errors.New("name is empty"))
	}

	permissions, err := strconv.Atoi(args[2])
	if err != nil {
		return fromError(errors.New("permissions is not number"))
	}

	var settings bridge.HiveDeviceBackupSettings
	err = json.Unmarshal([]byte(args[3]), &settings)
	if err != nil {
		return fromError(fmt.Errorf("cannot parse settings: %w", err))
	}

	err = commands_facade.HiveUpdateDeviceSettings(bridge.HiveUpdateDeviceIn{
		DeviceId:    deviceId,
		Name:        name,
		Permissions: uint(permissions),
		Settings:    settings,
	})
	if err != nil {
		return fromError(err)
	}

	return fromString("updated")
}

func commandDevice(args []string) bridge.CommandOut {
	if len(args) != 1 {
		return fromError(errors.New("DeviceId not provided"))
	}

	deviceId, err := strconv.Atoi(args[0])
	if err != nil {
		return fromError(err)
	}

	result, err := commands_facade.HiveListDevices()
	if err != nil {
		return fromError(err)
	}

	var device *storage.Device
	for _, dev := range result.Devices {
		if dev.ID == deviceId {
			device = &dev
			break
		}
	}

	if device == nil {
		return fromError(errors.New("device not found"))
	}

	var settings string
	if device.BackupSettings == nil {
		settings = "nil"
	} else {
		settings = *device.BackupSettings
	}

	var out [][]string = [][]string{
		{"ID", strconv.Itoa(device.ID)},
		{"Name", device.Name},
		{"CreatedAt", device.CreatedAt.String()},
		{"LastUploadedAt", fmt.Sprintf("%v", device.LastUploadedAt)},
		{"Permissions", strconv.Itoa(int(device.Permissions))},
		{"BackupSettings", settings},
	}
	return fromString(utils.AsTable(out))
}

func commandDevices(_ []string) bridge.CommandOut {
	result, err := commands_facade.HiveListDevices()
	if err != nil {
		return fromError(err)
	}

	var out [][]string
	out = append(out, []string{"ID", "Name", "CreatedAt"})
	for _, dev := range result.Devices {
		out = append(out, []string{strconv.Itoa(dev.ID), dev.Name, dev.CreatedAt.String()})
	}
	return fromString(utils.AsTable(out))
}

func commandStatus(_ []string) bridge.CommandOut {
	result := commands_facade.GetHiveStatus()
	contentResult, err := commands_facade.GetHiveContentStatus()
	if err != nil {
		return fromError(err)
	}

	var out [][]string = [][]string{
		{"Active", strconv.FormatBool(result.Active)},
		{"IsWritable", strconv.FormatBool(result.IsWritable)},
		{"ContentSize", strconv.FormatInt(contentResult.ContentSize/(1024*1024), 10) + "mb"},
		{"ContentFiles", strconv.FormatInt(int64(contentResult.ContentFiles), 10)},
	}
	return fromString(utils.AsTable(out))
}

func commandSignout(args []string) bridge.CommandOut {
	if len(args) != 1 {
		return fromError(errors.New("DeviceId not provided"))
	}

	deviceId, err := strconv.Atoi(args[0])
	if err != nil {
		return fromError(err)
	}

	err = commands_facade.HiveSignoutDevice(bridge.HiveSignoutDeviceIn{
		DeviceId: deviceId,
	})
	if err != nil {
		return fromError(err)
	}

	return fromString("completed")
}

func commandSignup(args []string) bridge.CommandOut {
	if len(args) == 0 {
		if signupStarted {
			return fromError(errors.New("already in signup process"))
		}
		signupStarted = true
		signupToken = nil
		signupRemoteIP = nil
		commands_facade.NewDeviceStartListener(func(token string, remoteIP string) {
			signupRemoteIP = &remoteIP
			signupToken = &token
		})
		return fromString("signup started")
	} else {
		if !signupStarted {
			return fromError(errors.New("not in signup process"))
		}
		switch args[0] {
		case "list":
			if signupToken == nil {
				return fromError(errors.New("no incoming request"))
			}
			return fromString(utils.AsTable([][]string{
				{"TOKEN", *signupToken},
				{"IP", *signupRemoteIP},
			}))
		case "approve", "decline":
			if signupToken == nil {
				return fromError(errors.New("no incoming request"))
			}
			commands_facade.NewDevicePutInput(args[0] == "approve")
			signupStarted = false
			signupToken = nil
			commands_facade.NewDeviceStopListener()
			return fromString("completed")
		case "stop":
			signupStarted = false
			signupToken = nil
			commands_facade.NewDeviceStopListener()
			return fromString("signup stopped")
		}
	}

	return fromError(errors.New("unsupported command style"))
}

func commandStop(_ []string) bridge.CommandOut {
	err := commands_facade.HiveStop()
	if err != nil {
		return fromError(err)
	}

	go func() {
		time.Sleep(2 * time.Second)
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		srv.Shutdown(ctx)
	}()

	return fromString("stopped")
}

func fromError(err error) bridge.CommandOut {
	return bridge.CommandOut{
		Output: err.Error(),
		Failed: true,
	}
}

func fromString(result string) bridge.CommandOut {
	return bridge.CommandOut{
		Output: result,
	}
}

func processCommand(dto bridge.CommandIn) bridge.CommandOut {
	switch dto.Command {
	case "stop":
		return commandStop(dto.Args)
	case "signup":
		return commandSignup(dto.Args)
	case "signout":
		return commandSignout(dto.Args)
	case "status":
		return commandStatus(dto.Args)
	case "devices":
		return commandDevices(dto.Args)
	case "device":
		return commandDevice(dto.Args)
	case "update":
		return commandUpdate(dto.Args)
	default:
		return fromError(errors.New("unsupported command"))
	}
}
