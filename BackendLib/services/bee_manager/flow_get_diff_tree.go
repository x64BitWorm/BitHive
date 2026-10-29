package bee_manager

import (
	"fmt"
	"path/filepath"
	"strconv"
	"strings"
	"unilib/models"
	"unilib/models/common_dto"
	"unilib/models/messages"
	"unilib/services"
)

func (bm *BeeManager) FlowGetGetDiffTree(profile *common_dto.DeviceBackupSettings, params common_dto.DiffTreeParams) (*common_dto.OutboxFiles, error) {
	cw, err := bm.createAuthClient("GetDiffTree")
	if err != nil {
		return nil, fmt.Errorf("cannot init client: %w", err)
	}
	defer cw.Close()

	beePaths := make([]string, 0)
	for _, path := range profile.BackupPaths {
		beePath := path.GetAbsolutePath()
		if beePath == nil {
			continue
		}
		beePaths = append(beePaths, *beePath)
	}

	tree, err := bm.fileTreeManager.GetFromPaths(beePaths, models.CALCULATE_SIZE_HASH, nil, true)
	if err != nil {
		return nil, fmt.Errorf("cannot obtain tree: %w", err)
	}

	err = cw.Write(10, &messages.FileTreeMsg{
		Tree:   tree,
		Params: params,
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send file tree: %w", err)
	}

	msg, err := cw.Read(10, messages.MsgTypeFileTree)
	if err != nil {
		return nil, fmt.Errorf("cannot read hive tree message: %w", err)
	}
	var msgData services.FileTree
	switch m := msg.(type) {
	case *messages.FileTreeMsg:
		if !m.IsWritable {
			return nil, fmt.Errorf("hive content device unavailable")
		}
		msgData = m.Tree
	default:
		return nil, fmt.Errorf("wrong answer payload")
	}

	result := common_dto.OutboxFiles{
		Files: make([]common_dto.UnifiedFile, 0, len(msgData)),
	}
	for path := range msgData {
		parts := strings.Split(path, ":")
		if len(parts) != 2 {
			continue
		}
		typeIdx, err := strconv.Atoi(parts[0])
		if err != nil || typeIdx >= len(profile.BackupPaths) {
			continue
		}
		fType := profile.BackupPaths[typeIdx].Type
		var fValue string
		if fType == common_dto.FileTypePath {
			fValue = filepath.Join(profile.BackupPaths[typeIdx].Value, parts[1])
		} else {
			fValue = parts[1]
		}
		result.Files = append(result.Files, common_dto.UnifiedFile{
			Type:  fType,
			Value: fValue,
		})
	}

	return &result, nil
}

func (bm *BeeManager) FlowGetTypeTree(files []string, typeValue string) (*common_dto.OutboxFiles, error) {
	var result common_dto.OutboxFiles
	result.Files = make([]common_dto.UnifiedFile, len(files))
	for i := range files {
		result.Files[i] = common_dto.UnifiedFile{
			Type:  typeValue,
			Value: files[i],
		}
	}
	return &result, nil
}
