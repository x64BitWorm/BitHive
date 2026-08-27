package hive_manager

import (
	"context"
	"log"
	"time"
	"unilib/models/messages"
	"unilib/network"
)

type Signal struct{}

func (p *Signal) GetInfo() network.ProcessorInfo {
	return network.ProcessorInfo{
		Slug:     "Signal",
		NeedAuth: true,
		Managed:  true,
	}
}

func (p *Signal) Process(cw *network.ConnWrapper, prCtx ProcessorContext) (*network.Processor[ProcessorContext], error) {
	prCtx.Hive.connectedDevicesMutex.Lock()
	messagesChan := make(chan messages.Signal)
	if _, ok := prCtx.Hive.connectedDevices[*prCtx.DeviceId]; ok {
		prCtx.Hive.connectedDevicesMutex.Unlock()
		return nil, nil
	}
	prCtx.Hive.connectedDevices[*prCtx.DeviceId] = messagesChan
	prCtx.Hive.connectedDevicesMutex.Unlock()

	ctx, cancel := context.WithCancel(context.Background())
	go func() {
		stub := make([]byte, 1)
		(*cw.Conn).SetReadDeadline(time.Now().AddDate(1, 0, 0))
		_, _ = (*cw.Conn).Read(stub)
		cancel()
	}()

loop:
	for {
		select {
		case <-ctx.Done():
			break loop
		case msg, ok := <-messagesChan:
			if !ok {
				break loop
			}
			err := cw.Write(1, &msg)
			if err != nil {
				log.Printf("Cannot send signal to %d\n", *prCtx.DeviceId)
			}
		}
	}

	prCtx.Hive.connectedDevicesMutex.Lock()
	delete(prCtx.Hive.connectedDevices, *prCtx.DeviceId)
	prCtx.Hive.connectedDevicesMutex.Unlock()
	return nil, nil
}
