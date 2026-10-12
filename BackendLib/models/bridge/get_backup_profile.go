package bridge

import "time"

type GetBackupProfileOut struct {
	RootFolder    string                  `json:"rootFolder"`
	BackupPeriod  time.Duration           `json:"backupPeriod"`
	BackupPaths   []BackupSettingsRuleOut `json:"backupPaths"`
	UploadBlocked bool                    `json:"uploadBlocked"`
	ErrorOut      `json:"error"`
}

type BackupSettingsRuleOut struct {
	Dir   string `json:"dir"`
	Type  string `json:"type"`
	Value string `json:"value"`
}
