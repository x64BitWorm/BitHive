package hive_manager

import (
	"fmt"
	"unilib/models/messages"
	"unilib/network"
)

type GetBackupProfile struct{}

func (p *GetBackupProfile) GetInfo() network.ProcessorInfo {
	return network.ProcessorInfo{
		Slug:     "GetBackupProfile",
		NeedAuth: true,
		Managed:  false,
	}
}

func (p *GetBackupProfile) Process(cw *network.ConnWrapper, prCtx ProcessorContext) (*network.Processor[ProcessorContext], error) {
	backupSettings, err := prCtx.Hive.Db.GetDeviceBackupSettings(*prCtx.DeviceId)
	if err != nil {
		return nil, fmt.Errorf("cannot find backup settings: %w", err)
	}

	err = cw.Write(1, &messages.DeviceBackupSettingsMsg{
		UploadBlocked:        prCtx.Hive.config.UploadBlocked,
		DeviceBackupSettings: *backupSettings,
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send backup settings: %w", err)
	}

	return nil, nil
}
