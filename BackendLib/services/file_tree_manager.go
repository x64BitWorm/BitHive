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

func (ftm *FileTreeManager) GetFromPaths(paths []string, calcHash bool, newerThanDays *int) (FileTree, error) {
	result := make(FileTree)
	var afterDate time.Time
	if newerThanDays != nil {
		afterDate = time.Now().AddDate(0, 0, -*newerThanDays)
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
