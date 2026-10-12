package models

import (
	"unilib/network"
)

const (
	CALCULATE_SIZE_HASH bool = true
)

type HiveConfig[T any] struct {
	WorkingPath   string
	ContentPath   string
	UploadBlocked bool

	ListenInterface string
	ListenPort      int16

	Processors []network.Processor[T]
}

type BeeConfig struct {
	WorkingPath string
	Port        int16
}
