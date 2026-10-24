package messages

const (
	StatusSuccess = 1
	StatusFail    = 2
	StatusFinish  = 3
)

type StatusFlag struct {
	Status int
}

func (*StatusFlag) GetID() byte {
	return byte(MsgTypeStatusFlag)
}
func (*StatusFlag) GetEmpty() Message {
	return &StatusFlag{}
}
func (*StatusFlag) GetMaxSize() int {
	return 128
}
