package messages

type FileTreeMsg struct {
	Tree       map[string]int
	IsWritable bool
}

func (*FileTreeMsg) GetID() byte {
	return byte(MsgTypeFileTree)
}
func (*FileTreeMsg) GetEmpty() Message {
	return &FileTreeMsg{}
}
