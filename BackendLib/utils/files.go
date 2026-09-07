package utils

import (
	"fmt"
	"os"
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
