package hive_manager

import (
	"fmt"
	"os"
	"unilib/models/common_dto"
	"unilib/models/messages"
	"unilib/network"
)

type ListTree struct{}

func (p *ListTree) GetInfo() network.ProcessorInfo {
	return network.ProcessorInfo{
		Slug:     "ListTree",
		NeedAuth: true,
		Managed:  false,
	}
}

func (p *ListTree) Process(cw *network.ConnWrapper, prCtx ProcessorContext) (*network.Processor[ProcessorContext], error) {
	_, err := prCtx.Hive.Db.GetDeviceBackupSettings(*prCtx.DeviceId)
	if err != nil {
		return nil, fmt.Errorf("cannot find backup settings: %w", err)
	}

	msg, err := cw.Read(2, messages.MsgTypeListTree)
	if err != nil {
		return nil, fmt.Errorf("cannot read list tree message: %w", err)
	}
	var path string
	switch m := msg.(type) {
	case *messages.ListTreeMsg:
		path = m.Path
	default:
		return nil, fmt.Errorf("wrong answer payload")
	}

	device := prCtx.Hive.Db.FindDevice(prCtx.DeviceId, nil)
	if device == nil {
		return nil, fmt.Errorf("cannot find device: %w", err)
	}

	entries := make([]messages.ListTreeEntry, 0)
	if path == "/" {
		if device.Permissions&uint(common_dto.PermReadAllDevicesContent) != 0 {
			devices := prCtx.Hive.Db.ListDevices()
			for _, dev := range devices {
				entries = append(entries, messages.ListTreeEntry{
					Name:      dev.Name,
					IsDir:     true,
					CreatedAt: dev.CreatedAt,
				})
			}
		} else {
			entries = append(entries, messages.ListTreeEntry{
				Name:      device.Name,
				IsDir:     true,
				CreatedAt: device.CreatedAt,
			})
		}
	} else if folder := prCtx.Hive.HasPathAccess(path, device); folder != nil {
		fEntries, err := os.ReadDir(*folder)
		if err != nil {
			return nil, fmt.Errorf("cannot open folder: %w", err)
		}

		for _, entry := range fEntries {
			info, err := entry.Info()
			if err != nil {
				entries = append(entries, messages.ListTreeEntry{
					Name:  entry.Name(),
					IsDir: entry.IsDir(),
				})
			} else {
				entries = append(entries, messages.ListTreeEntry{
					Name:      entry.Name(),
					IsDir:     entry.IsDir(),
					Size:      info.Size(),
					CreatedAt: info.ModTime(),
				})
			}
		}
	}

	err = cw.WriteEx(2, &messages.ListTreeMsg{
		Path:    path,
		Entries: entries,
	}, true)
	if err != nil {
		return nil, fmt.Errorf("cannot send response: %w", err)
	}

	return nil, nil
}
