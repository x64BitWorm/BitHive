package models

import (
	"fmt"
	"unilib/network"
)

const (
	CALCULATE_SIZE_HASH bool = true
)

type HiveConfig[T any] struct {
	WorkingPath   string
	ContentPath   string
	InstantPath   string
	UploadBlocked bool

	ListenInterface string
	ListenPort      int16

	Processors []network.Processor[T]
}

func (hc *HiveConfig[T]) Validate() error {
	if hc.WorkingPath == "" {
		return fmt.Errorf("empty WorkingPath")
	}
	if hc.ContentPath == "" {
		return fmt.Errorf("empty ContentPath")
	}
	if hc.InstantPath == "" {
		return fmt.Errorf("empty InstantPath")
	}
	if hc.ListenInterface == "" {
		return fmt.Errorf("empty ListenInterface")
	}
	if hc.ListenPort == 0 {
		return fmt.Errorf("empty ListenPort")
	}
	if len(hc.Processors) == 0 {
		return fmt.Errorf("empty Processors")
	}

	return nil
}

type BeeConfig struct {
	WorkingPath   string
	DownloadsPath string
	Port          int16
}

func (bc *BeeConfig) Validate() error {
	if bc.WorkingPath == "" {
		return fmt.Errorf("empty WorkingPath")
	}
	if bc.DownloadsPath == "" {
		return fmt.Errorf("empty DownloadsPath")
	}
	if bc.Port == 0 {
		return fmt.Errorf("empty Port")
	}

	return nil
}
