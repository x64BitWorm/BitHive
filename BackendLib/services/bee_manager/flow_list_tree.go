package bee_manager

import (
	"fmt"
	"unilib/models/common_dto"
	"unilib/models/messages"
)

func (bm *BeeManager) FlowListTree(request *common_dto.ListTreeRequest) (*common_dto.ListTreeResponse, error) {
	profile, err := bm.FlowGetBackupProfile(false)
	if err != nil {
		return nil, fmt.Errorf("cannot get backup profile: %w", err)
	}

	beePath := bm.GetOutputFilePath(common_dto.UnifiedFile{
		Type:  "path",
		Value: request.Path,
	}, profile)

	cw, err := bm.createAuthClient("ListTree")
	if err != nil {
		return nil, fmt.Errorf("cannot init client: %w", err)
	}
	defer cw.Close()

	err = cw.Write(2, &messages.ListTreeMsg{
		Path: request.Path,
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send request: %w", err)
	}

	msg, err := cw.Read(10, messages.MsgTypeListTree)
	if err != nil {
		return nil, fmt.Errorf("cannot read list tree message: %w", err)
	}
	var msgData common_dto.ListTreeResponse
	switch m := msg.(type) {
	case *messages.ListTreeMsg:
		msgData = common_dto.ListTreeResponse{
			Path:    m.Path,
			BeePath: beePath,
			Entries: make([]common_dto.TreeEntry, len(m.Entries)),
		}
		for i, entry := range m.Entries {
			msgData.Entries[i] = common_dto.TreeEntry{
				Name:      entry.Name,
				Size:      entry.Size,
				IsDir:     entry.IsDir,
				CreatedAt: entry.CreatedAt,
			}
		}
	default:
		return nil, fmt.Errorf("wrong answer payload")
	}

	return &msgData, nil
}
