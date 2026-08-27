package hive_manager

import (
	"fmt"
	"unilib/models/messages"
	"unilib/network"
)

type Ping struct{}

func (p *Ping) GetInfo() network.ProcessorInfo {
	return network.ProcessorInfo{
		Slug:     "Ping",
		NeedAuth: false,
		Managed:  false,
	}
}

func (p *Ping) Process(cw *network.ConnWrapper, prCtx ProcessorContext) (*network.Processor[ProcessorContext], error) {
	err := cw.Write(1, &messages.StatusFlag{
		Status: messages.StatusSuccess,
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send StatusFlag: %w", err)
	}

	return nil, nil
}
