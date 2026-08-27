package services

import (
	"fmt"
	"io/fs"
	"path/filepath"
	"strconv"
)

type FileTree map[string]int

type FileTreeManager struct {
}

func NewFileTreeManager() *FileTreeManager {
	return &FileTreeManager{}
}

func (ftm *FileTreeManager) GetFromPaths(paths []string) (FileTree, error) {
	result := make(FileTree)

	for idx, path := range paths {
		pathLen := len(path)
		err := filepath.WalkDir(path, func(path string, d fs.DirEntry, err error) error {
			if err != nil {
				return nil
			}
			if !d.IsDir() {
				info, err := d.Info()
				if err != nil {
					return nil
				}
				result[strconv.Itoa(idx)+":"+path[pathLen:]] = int(info.Size())
			}
			return nil
		})
		if err != nil {
			return nil, fmt.Errorf("cannot read root dir - %s", path)
		}
	}

	return result, nil
}

func (ftm *FileTreeManager) GetIncrementalDiff(from FileTree, to FileTree, includeChanges bool) FileTree {
	result := make(FileTree)

	for file := range to {
		if hash, ok := from[file]; ok {
			if includeChanges && hash != to[file] {
				result[file] = to[file]
			}
		} else {
			result[file] = to[file]
		}
	}

	return result
}
