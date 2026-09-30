package common_dto

import (
	"path/filepath"
	"strings"
	"time"
)

type DevicePermissions uint

const (
	PermReadAllDevicesContent DevicePermissions = 1 << iota
)

type BackupSettingsRule struct {
	Dir string // photos
	BindPath
}

func (bsr *BackupSettingsRule) ToHivePath(fileValue string) string {
	if bsr.Type == "path" {
		return filepath.Join(bsr.Dir, fileValue[len(bsr.Value):])
	} else {
		return filepath.Join(bsr.Dir, fileValue)
	}
}

type DeviceBackupSettings struct {
	RootFolder   string
	BackupPeriod time.Duration
	BackupPaths  []BackupSettingsRule
}

func (dbs *DeviceBackupSettings) FindRule(fileType string, fileValue string) *BackupSettingsRule {
	if fileType == "path" {
		for _, rule := range dbs.BackupPaths {
			if rule.Type == "path" && strings.HasPrefix(fileValue, rule.Value) {
				return &rule
			}
		}
	} else {
		for _, rule := range dbs.BackupPaths {
			if rule.Type == fileType {
				return &rule
			}
		}
	}
	return nil
}

type DeviceTreeEntry struct {
	RuleIdx int
	Path    string
	Size    int
}

type DeviceTree struct {
	Entries []DeviceTreeEntry
}
