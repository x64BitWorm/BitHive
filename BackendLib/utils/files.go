package utils

import (
	"fmt"
	"io"
	"os"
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
		if part == "." || part == ".." {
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
