package bridge

type BeeStartIn struct {
	WorkingPath    string `json:"workingPath"`
	DownloadsPath  string `json:"downloadsPath"`
	EncryptWithKey string `json:"encryptWithKey"`
	ListenPort     int    `json:"listenPort"`
}
