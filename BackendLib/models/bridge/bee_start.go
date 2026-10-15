package bridge

type BeeStartIn struct {
	WorkingPath   string `json:"workingPath"`
	DownloadsPath string `json:"downloadsPath"`
	ListenPort    int    `json:"listenPort"`
}
