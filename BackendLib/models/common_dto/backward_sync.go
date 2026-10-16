package common_dto

import "time"

type ListTreeRequest struct {
	Path string
}

type TreeEntry struct {
	Name      string
	Size      int64
	IsDir     bool
	CreatedAt time.Time
}

type ListTreeResponse struct {
	Path    string
	BeePath *string
	Entries []TreeEntry
}
