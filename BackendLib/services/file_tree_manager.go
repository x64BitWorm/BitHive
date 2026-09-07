package services

import (
	"fmt"
	"io/fs"
	"path/filepath"
	"strconv"
)

type FileTree map[string]int

func (ft *FileTree) AsNormalizedSlashes() *FileTree {
	result := make(FileTree)
	for key, val := range *ft {
		result[filepath.ToSlash(key)] = val
	}
	return &result
}

type FileTreeManager struct {
}

func NewFileTreeManager() *FileTreeManager {
	return &FileTreeManager{}
}

func (ftm *FileTreeManager) GetFromPaths(paths []string, calcHash bool) (FileTree, error) {
	result := make(FileTree)

	for idx, path := range paths {
		pathLen := len(path)
		err := filepath.WalkDir(path, func(path string, d fs.DirEntry, err error) error {
			if err != nil || d.IsDir() {
				return nil
			}

			hash := 0
			if calcHash {
				info, _ := d.Info()
				hash = int(info.Size())
			}

			result[strconv.Itoa(idx)+":"+path[pathLen:]] = hash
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
