package utils

import (
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"
)

func MapToFile(lines map[string]int, fileName string) {
	file, err := os.Create(fileName)
	if err != nil {
		panic(err)
	}

	defer file.Close()

	for val, _ := range lines {
		_, err := fmt.Fprintln(file, val)
		if err != nil {
			panic(err)
		}
	}
}

func IsWritable(path string) bool {
	info, err := os.Stat(path)
	if err != nil {
		return false
	}
	if !info.IsDir() {
		return false
	}

	tmpFile, err := os.CreateTemp(path, "write_test_*.tmp")
	if err != nil {
		return false
	}

	tmpFile.Close()
	os.Remove(tmpFile.Name())

	return true
}

func IsPathSafe(path string) bool {
	for _, part := range strings.FieldsFunc(path, func(r rune) bool {
		return r == '/' || r == '\\'
	}) {
		if part == "." || part == ".." || strings.TrimRight(part, ". ") == "" {
			return false
		}
	}
	return true
}

func CopyFile(src, dst string) error {
	source, err := os.Open(src)
	if err != nil {
		return fmt.Errorf("cannot open src file: %w", err)
	}
	defer source.Close()

	destination, err := os.Create(dst)
	if err != nil {
		return fmt.Errorf("cannot open dst file: %w", err)
	}
	defer destination.Close()

	_, err = io.Copy(destination, source)
	if err != nil {
		return fmt.Errorf("cannot copy data: %w", err)
	}

	return destination.Sync()
}

func GetFileHeader(path string, headerSize int) (exists bool, header []byte, fileSize int64) {
	header = make([]byte, headerSize)
	file, err := os.Open(path)
	if err != nil {
		if errors.Is(err, os.ErrNotExist) {
			return false, header, 0
		}
		return false, header, 0
	}
	defer file.Close()

	stat, err := file.Stat()
	if err != nil {
		return false, header, 0
	}
	fileSize = stat.Size()

	if headerSize <= 0 {
		return true, header, fileSize
	}

	_, err = io.ReadFull(file, header)
	if err != nil && !errors.Is(err, io.ErrUnexpectedEOF) && !errors.Is(err, io.EOF) {
		return true, header, fileSize
	}

	return true, header, fileSize
}

func IsValidFileName(s string) bool {
	if s == "" {
		return false
	}

	base := filepath.Base(s)

	if base == "." || base == ".." {
		return false
	}

	if s != base {
		return false
	}

	return true
}
