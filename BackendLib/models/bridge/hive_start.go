package bridge

type HiveStartIn struct {
	WorkingPath     string `json:"workingPath"`
	ContentPath     string `json:"contentPath"`
	UploadBlocked   bool   `json:"uploadBlocked"`
	ListenInterface string `json:"listenInterface"`
	ListenPort      int    `json:"listenPort"`
}
