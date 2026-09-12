package hive_manager

import (
	"fmt"
	"path/filepath"
	"unilib/models"
	"unilib/models/messages"
	"unilib/network"
	"unilib/services"
	"unilib/utils"
)

type GetDiffTree struct{}

func (p *GetDiffTree) GetInfo() network.ProcessorInfo {
	return network.ProcessorInfo{
		Slug:     "GetDiffTree",
		NeedAuth: true,
		Managed:  false,
	}
}

func (p *GetDiffTree) Process(cw *network.ConnWrapper, prCtx ProcessorContext) (*network.Processor[ProcessorContext], error) {
	profile, err := prCtx.Hive.Db.GetDeviceBackupSettings(*prCtx.DeviceId)
	if err != nil {
		return nil, fmt.Errorf("cannot find backup settings: %w", err)
	}
	hivePaths := make([]string, 0)
	for _, path := range profile.BackupPaths {
		hivePaths = append(hivePaths, filepath.Join(prCtx.Hive.config.ContentPath, profile.RootFolder, path.Dir))
	}

	msg, err := cw.Read(10, messages.MsgTypeFileTree)
	if err != nil {
		return nil, fmt.Errorf("cannot read bee tree message: %w", err)
	}
	var beeTree services.FileTree
	switch m := msg.(type) {
	case *messages.FileTreeMsg:
		beeTree = m.Tree
	default:
		return nil, fmt.Errorf("wrong answer payload")
	}

	if !utils.IsWritable(prCtx.Hive.GetContentPath()) {
		err = cw.Write(10, &messages.FileTreeMsg{
			Tree:       nil,
			IsWritable: false,
		})
		if err != nil {
			return nil, fmt.Errorf("cannot send empty file tree: %w", err)
		}
		return nil, nil
	}

	hiveTree, err := prCtx.Hive.fileTreeManager.GetFromPaths(hivePaths, models.CALCULATE_SIZE_HASH)
	if err != nil {
		return nil, fmt.Errorf("cannot obtain tree: %w", err)
	}

	hiveTree = *hiveTree.AsNormalizedSlashes()
	beeTree = *beeTree.AsNormalizedSlashes()
	diffTree := prCtx.Hive.fileTreeManager.GetIncrementalDiff(hiveTree, beeTree, false)

	err = cw.Write(10, &messages.FileTreeMsg{
		Tree:       diffTree,
		IsWritable: true,
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send file tree: %w", err)
	}

	return nil, nil
}
