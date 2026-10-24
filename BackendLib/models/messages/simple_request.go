package messages

const (
	RequestGetBackupProfile = 1
)

type SimpleRequest struct {
	Type int
}

func (*SimpleRequest) GetID() byte {
	return byte(MsgTypeSimpleRequest)
}
func (*SimpleRequest) GetEmpty() Message {
	return &SimpleRequest{}
}
func (*SimpleRequest) GetMaxSize() int {
	return 128
}
