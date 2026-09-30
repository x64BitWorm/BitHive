package bridge

import "time"

type HiveUpdateDeviceIn struct {
	DeviceId    int                      `json:"deviceId"`
	Settings    HiveDeviceBackupSettings `json:"settings"`
	Name        string                   `json:"name"`
	Permissions uint                     `json:"permissions"`
}

type HiveDeviceBackupSettings struct {
	RootFolder   string           `json:"rootFolder"`
	BackupPeriod time.Duration    `json:"backupPeriod"`
	BackupPaths  []HiveDevicePath `json:"backupPaths"`
}

type HiveDevicePath struct {
	Dir   string `json:"dir"`
	Type  string `json:"type"`
	Value string `json:"value"`
}
