package messages

const (
	SignalTypeCheckTree = 1
)

type Signal struct {
	Type int
	Args []string
}

func (*Signal) GetID() byte {
	return byte(MsgTypeSignal)
}
func (*Signal) GetEmpty() Message {
	return &Signal{}
}
func (*Signal) GetMaxSize() int {
	return 2048
}
