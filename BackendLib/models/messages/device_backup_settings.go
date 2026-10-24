package messages

import "unilib/models/common_dto"

type DeviceBackupSettingsMsg struct {
	UploadBlocked bool
	common_dto.DeviceBackupSettings
}

func (*DeviceBackupSettingsMsg) GetID() byte {
	return byte(MsgTypeDeviceBackupSettings)
}
func (*DeviceBackupSettingsMsg) GetEmpty() Message {
	return &DeviceBackupSettingsMsg{}
}
func (*DeviceBackupSettingsMsg) GetMaxSize() int {
	return 128 * 1024
}
