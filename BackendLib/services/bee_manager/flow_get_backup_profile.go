package bee_manager

import (
	"fmt"
	"unilib/models/common_dto"
	"unilib/models/messages"
)

func (bm *BeeManager) FlowGetBackupProfile() (*common_dto.DeviceBackupSettings, error) {
	cw, err := bm.createAuthClient("GetBackupProfile")
	if err != nil {
		return nil, fmt.Errorf("cannot init client: %w", err)
	}
	defer cw.Close()

	msg, err := cw.Read(1, messages.MsgTypeDeviceBackupSettings)
	if err != nil {
		return nil, fmt.Errorf("cannot read message")
	}
	switch m := msg.(type) {
	case *messages.DeviceBackupSettingsMsg:
		return &m.DeviceBackupSettings, nil
	}

	return nil, fmt.Errorf("invalid message type")
}
