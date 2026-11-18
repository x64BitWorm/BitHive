package bee_manager

import (
	"fmt"
	"unilib/models/messages"
)

func (bm *BeeManager) FlowGetThumbnails(path string, files []string) (map[string][]byte, error) {
	cw, err := bm.createAuthClient("GetThumbnails")
	if err != nil {
		return nil, fmt.Errorf("cannot init client: %w", err)
	}
	defer cw.Close()

	err = cw.Write(2, &messages.GetThumbnailsMsg{
		Path:  path,
		Files: files,
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send request: %w", err)
	}

	msg, err := cw.Read(5, messages.MsgTypeGetThumbnails)
	if err != nil {
		return nil, fmt.Errorf("cannot read GetThumbnails message: %w", err)
	}
	result := make(map[string][]byte)
	switch m := msg.(type) {
	case *messages.GetThumbnailsMsg:
		result = m.Thumbnails
	default:
		return nil, fmt.Errorf("wrong answer payload")
	}

	return result, nil
}
