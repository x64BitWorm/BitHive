package utils

import (
	"fmt"
	"os"
)

func TryRecover() {
	if r := recover(); r != nil {
		fmt.Fprintln(os.Stderr, "[RECOVERED]", r)
	}
}
