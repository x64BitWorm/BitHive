package messages

type InitialHello struct {
	ProcessorSlug string
	Fields        map[string]string
}

func (*InitialHello) GetID() byte {
	return byte(MsgTypeInitialHello)
}
func (*InitialHello) GetEmpty() Message {
	return &InitialHello{}
}
