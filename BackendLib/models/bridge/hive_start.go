package bridge

type HiveStartIn struct {
	WorkingPath       string `json:"workingPath"`
	ContentPath       string `json:"contentPath"`
	BackupContentPath string `json:"backupContentPath"`
	InstantPath       string `json:"instantPath"`
	UploadBlocked     bool   `json:"uploadBlocked"`
	ListenInterface   string `json:"listenInterface"`
	ListenPort        int    `json:"listenPort"`
	DisableUdpBeacon  bool   `json:"disableUdpBeacon"`
}
