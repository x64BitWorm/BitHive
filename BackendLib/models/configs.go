package models

import (
	"unilib/network"
)

type HiveConfig[T any] struct {
	WorkingPath string
	ContentPath string

	ListenInterface string
	ListenPort      int16

	Processors []network.Processor[T]
}

type BeeConfig struct {
	WorkingPath string
	Port        int16
}
