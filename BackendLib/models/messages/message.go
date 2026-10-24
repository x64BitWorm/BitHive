package messages

type Message interface {
	GetID() byte
	GetEmpty() Message
	GetMaxSize() int
}
