package bridge

type SyncTreeIn struct {
	DeadlineSeconds int `json:"deadlineSeconds"`

	InstantFiles  []string `json:"instantFiles"`
	DownloadFiles []string `json:"downloadFiles"`

	UploadDiff            bool `json:"uploadDiff"`
	DownloadNewerThanDays *int `json:"downloadNewerThanDays"`
}

type SyncTreeOut struct {
	Files     []SyncTreeFileOut `json:"files"`
	FilesLeft int               `json:"filesLeft"`
	ErrorOut  `json:"error"`
}

type SyncTreeFileOut struct {
	Size  int64  `json:"size"`
	Type  string `json:"type"`
	Value string `json:"value"`
}
