package bridge

type SyncTreeIn struct {
	DeadlineSeconds int `json:"deadlineSeconds"`
}

type SyncTreeOut struct {
	Files     []SyncTreeFileOut `json:"files"`
	FilesLeft int
	ErrorOut  `json:"error"`
}

type SyncTreeFileOut struct {
	Size  int64  `json:"size"`
	Type  string `json:"type"`
	Value string `json:"value"`
}
