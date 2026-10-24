package utils

import (
	"fmt"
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
