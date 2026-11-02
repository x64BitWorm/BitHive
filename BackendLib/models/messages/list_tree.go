package messages

import "time"

type ListTreeEntry struct {
	Name      string
	Size      int64
	IsDir     bool
	CreatedAt time.Time
}

type ListTreeMsg struct {
	Path    string
	Entries []ListTreeEntry
}

func (*ListTreeMsg) GetID() byte {
	return byte(MsgTypeListTree)
}
func (*ListTreeMsg) GetEmpty() Message {
	return &ListTreeMsg{}
}
func (*ListTreeMsg) GetMaxSize() int {
	return 1024 * 1024
}
