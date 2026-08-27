package bridge

type BeeStartIn struct {
	WorkingPath string `json:"workingPath"`
	ListenPort  int    `json:"listenPort"`
}
