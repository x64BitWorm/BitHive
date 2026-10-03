package bridge

type SyncStatusMessage struct {
	Files      int   `json:"files"`
	FilesTotal int   `json:"filesTotal"`
	Size       int64 `json:"size"`
}
