package network

type ProcessorInfo struct {
	Slug     string
	NeedAuth bool
	Managed  bool
}

type Processor[T any] interface {
	Process(cw *ConnWrapper, prCtx T) (*Processor[T], error)
	GetInfo() ProcessorInfo
}
