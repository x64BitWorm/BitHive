package services

import (
	"fmt"
	"io/fs"
	"path/filepath"
	"strconv"
	"strings"
	"time"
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

func (ftm *FileTreeManager) GetFromPaths(paths []string, calcHash bool, newerThanDays *int, includeIdx bool) (FileTree, error) {
	result := make(FileTree)
	var afterDate time.Time
	if newerThanDays != nil {
		now := time.Now()
		afterDate = time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, now.Location()).AddDate(0, 0, -*newerThanDays)
	}

	for idx, path := range paths {
		pathLen := len(path)
		err := filepath.WalkDir(path, func(path string, d fs.DirEntry, err error) error {
			if err != nil || d.IsDir() {
				return nil
			}

			var info fs.FileInfo
			if calcHash || newerThanDays != nil {
				info, err = d.Info()
				if err != nil {
					return nil
				}
			}

			if newerThanDays != nil && info.ModTime().Before(afterDate) {
				return nil
			}

			hash := 0
			if calcHash {
				hash = int(info.Size())
			}

			if includeIdx {
				result[strconv.Itoa(idx)+":"+path[pathLen:]] = hash
			} else {
				result[path[pathLen:]] = hash
			}
			return nil
		})
		if err != nil {
			return nil, fmt.Errorf("cannot read root dir - %s", path)
		}
	}

	return result, nil
}

type DiffMethod int

const (
	DiffIncludeNew DiffMethod = 1 << iota
	DiffDeleteMissing
	DiffReplaceChanged
)

func (ftm *FileTreeManager) GetIncrementalDiff(from FileTree, to FileTree, diffMode int) FileTree {
	result := make(FileTree)
	includeNew := (diffMode & int(DiffIncludeNew)) != 0
	deleteMissing := (diffMode & int(DiffDeleteMissing)) != 0
	replaceChanged := (diffMode & int(DiffReplaceChanged)) != 0

	for file := range to {
		if hash, ok := from[file]; ok {
			if replaceChanged && hash != to[file] {
				result[file] = to[file]
			}
		} else {
			if includeNew {
				result[file] = to[file]
			}
		}
	}
	if deleteMissing {
		for file := range from {
			if _, ok := to[file]; !ok {
				result[file] = -1 // Delete file
			}
		}
	}

	return result
}

func (ftm *FileTreeManager) FilterHiveFiles(tree *FileTree) {
	deleteKeys := make([]string, 0, len(*tree))
	for file := range *tree {
		if strings.HasSuffix(file, ".btat") {
			deleteKeys = append(deleteKeys, file)
		}
	}

	for _, key := range deleteKeys {
		delete(*tree, key)
	}
}
