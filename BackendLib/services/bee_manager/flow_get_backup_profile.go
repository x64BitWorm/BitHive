package bee_manager

import (
	"fmt"
	"unilib/models/messages"
	"unilib/utils"
)

var backupProfileCache = utils.NewCached[messages.DeviceBackupSettingsMsg](60)

func (bm *BeeManager) FlowGetBackupProfile(forceUpdate bool) (*messages.DeviceBackupSettingsMsg, error) {
	if !forceUpdate {
		if profile := backupProfileCache.GetIfActual(); profile != nil {
			return profile, nil
		}
	}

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
		backupProfileCache.Set(m)
		return m, nil
	}

	return nil, fmt.Errorf("invalid message type")
}
