package hive_manager

import (
	"errors"
	"fmt"
	"path/filepath"
	"unilib/models"
	"unilib/models/common_dto"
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
	var params common_dto.DiffTreeParams
	switch m := msg.(type) {
	case *messages.FileTreeMsg:
		beeTree = m.Tree
		params = m.Params
	default:
		return nil, fmt.Errorf("wrong answer payload")
	}

	isWritable := utils.IsWritable(prCtx.Hive.GetContentPath())
	if !params.FromHiveToBee && !isWritable {
		err = cw.Write(10, &messages.FileTreeMsg{
			Tree:       nil,
			IsWritable: false,
		})
		if err != nil {
			return nil, fmt.Errorf("cannot send empty file tree: %w", err)
		}
		return nil, nil
	}

	if !params.FromHiveToBee && params.HiveFilesNewerThanDays != nil {
		return nil, errors.New("wrong params invariant")
	}

	hiveTree, err := prCtx.Hive.fileTreeManager.GetFromPaths(hivePaths, models.CALCULATE_SIZE_HASH, params.HiveFilesNewerThanDays, true)
	if err != nil {
		return nil, fmt.Errorf("cannot obtain tree: %w", err)
	}

	hiveTree = *hiveTree.AsNormalizedSlashes()
	beeTree = *beeTree.AsNormalizedSlashes()

	var diffTree services.FileTree
	if params.FromHiveToBee {
		diffTree = prCtx.Hive.fileTreeManager.GetIncrementalDiff(beeTree, hiveTree, int(services.DiffIncludeNew))
		prCtx.Hive.fileTreeManager.FilterHiveFiles(&diffTree)
	} else {
		diffTree = prCtx.Hive.fileTreeManager.GetIncrementalDiff(hiveTree, beeTree, int(services.DiffIncludeNew))
	}

	err = cw.Write(10, &messages.FileTreeMsg{
		Tree:       diffTree,
		IsWritable: isWritable,
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send file tree: %w", err)
	}

	return nil, nil
}
