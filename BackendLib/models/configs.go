package models

import (
	"fmt"
	"unilib/network"
)

const (
	CALCULATE_SIZE_HASH bool = true
)

type HiveConfig[T any] struct {
	WorkingPath       string
	ContentPath       string
	BackupContentPath string
	InstantPath       string
	UploadBlocked     bool

	ListenInterface  string
	ListenPort       int16
	DisableUdpBeacon bool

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
	WorkingPath    string
	DownloadsPath  string
	EncryptWithKey string
	Port           int16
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

type ToolConfig struct {
	WorkingPath       string `yaml:"working_path"`
	ContentPath       string `yaml:"content_path"`
	BackupContentPath string `yaml:"backup_content_path"`
	InstantPath       string `yaml:"instant_path"`
	UploadBlocked     bool   `yaml:"upload_blocked"`
	ListenInterface   string `yaml:"listen_interface"`
	ListenPort        int    `yaml:"listen_port"`
	DisableUdpBeacon  bool   `yaml:"disable_udp_beacon"`
}

func (tc *ToolConfig) Validate() error {
	if tc.WorkingPath == "" {
		return fmt.Errorf("empty WorkingPath")
	}
	if tc.ContentPath == "" {
		return fmt.Errorf("empty ContentPath")
	}
	if tc.InstantPath == "" {
		return fmt.Errorf("empty InstantPath")
	}
	if tc.ListenInterface == "" {
		return fmt.Errorf("empty ListenInterface")
	}
	if tc.ListenPort == 0 {
		return fmt.Errorf("empty ListenPort")
	}

	return nil
}
