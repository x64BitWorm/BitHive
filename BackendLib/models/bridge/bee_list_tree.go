package bridge

import "time"

type BeeListTreeIn struct {
	Path string `json:"path"`
}

type TreeEntry struct {
	Name      string    `json:"name"`
	Size      int64     `json:"size"`
	IsDir     bool      `json:"isDir"`
	CreatedAt time.Time `json:"createdAt"`
}

type BeeListTreeOut struct {
	Path    string      `json:"path"`
	BeePath *string     `json:"beePath"`
	Error   *string     `json:"error"`
	Entries []TreeEntry `json:"entries"`
}
