package bridge

type HiveStartIn struct {
	WorkingPath     string `json:"workingPath"`
	ContentPath     string `json:"contentPath"`
	ListenInterface string `json:"listenInterface"`
	ListenPort      int    `json:"listenPort"`
}
