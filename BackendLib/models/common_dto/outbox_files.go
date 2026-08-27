package common_dto

import (
	"path/filepath"
	"unilib/utils"
)

const (
	FileTypePath          = "path"
	FileTypeInternalPhoto = "internal-photos"

	FileTypeInternalPhotoAndroidPath = "/storage/emulated/0/DCIM/Camera/"
)

type OutboxFiles struct {
	Files []UnifiedFile
}

type UnifiedFile struct {
	Type  string // internal, path
	Value string // photo, /sdcard/Downloads
}

type BindPath struct {
	Type  string // internal, path
	Value string // photo, /sdcard/Downloads
}

type UnifiedFileInfo struct {
	Size int64
	UnifiedFile
}

func (uf *UnifiedFile) GetAbsolutePath() *string {
	switch uf.Type {
	case FileTypeInternalPhoto:
		return utils.Ptr(filepath.Join(FileTypeInternalPhotoAndroidPath, uf.Value))
	case FileTypePath:
		return &uf.Value
	}
	return nil
}

func (uf *BindPath) GetAbsolutePath() *string {
	switch uf.Type {
	case FileTypeInternalPhoto:
		return utils.Ptr(filepath.Join(FileTypeInternalPhotoAndroidPath))
	case FileTypePath:
		return &uf.Value
	}
	return nil
}
