package common_dto

import (
	"path/filepath"
	"unilib/utils"
)

const (
	FileTypePath              = "path"
	InstantTypePath           = "instant"
	FileTypeInternalPhoto     = "internal-photos"
	FileTypeInternalDocuments = "internal-documents"
	FileTypeInternalDownload  = "internal-downloads"

	FileTypeInternalPhotoAndroidPath     = "/storage/emulated/0/DCIM/Camera/"
	FileTypeInternalDocumentsAndroidPath = "/storage/emulated/0/Documents/"
	FileTypeInternalDownloadAndroidPath  = "/storage/emulated/0/Download/"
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
	case FileTypeInternalDocuments:
		return utils.Ptr(filepath.Join(FileTypeInternalDocumentsAndroidPath, uf.Value))
	case FileTypeInternalDownload:
		return utils.Ptr(filepath.Join(FileTypeInternalDownloadAndroidPath, uf.Value))
	case FileTypePath, InstantTypePath:
		return &uf.Value
	}
	return nil
}

func (uf *BindPath) GetAbsolutePath() *string {
	switch uf.Type {
	case FileTypeInternalPhoto:
		return utils.Ptr(filepath.Join(FileTypeInternalPhotoAndroidPath))
	case FileTypeInternalDocuments:
		return utils.Ptr(filepath.Join(FileTypeInternalDocumentsAndroidPath))
	case FileTypeInternalDownload:
		return utils.Ptr(filepath.Join(FileTypeInternalDownloadAndroidPath))
	case FileTypePath:
		return &uf.Value
	}
	return nil
}
