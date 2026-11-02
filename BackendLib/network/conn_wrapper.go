package network

import (
	"encoding/json"
	"fmt"
	"io"
	"net"
	"slices"
	"time"
	"unilib/models/messages"
	"unilib/utils"
)

type ConnWrapper struct {
	Conn     *net.Conn
	handlers map[byte]messages.Message
}

func NewConnWrapper(conn *net.Conn, handlers []messages.Message) *ConnWrapper {
	handlersMap := make(map[byte]messages.Message, len(handlers))
	for _, h := range handlers {
		if _, ok := handlersMap[h.GetID()]; ok {
			panic(fmt.Sprintf("handler with id %d registered twice", h.GetID()))
		}
		handlersMap[h.GetID()] = h
	}
	return &ConnWrapper{
		Conn:     conn,
		handlers: handlersMap,
	}
}

func (cw *ConnWrapper) WriteEx(timeout int, msg messages.Message, useGzip bool) error {
	data, err := json.Marshal(msg)
	if err != nil {
		return fmt.Errorf("cannot marshal message: %w", err)
	}
	if useGzip {
		data, err = utils.GzipCompress(data)
		if err != nil {
			return fmt.Errorf("cannot gzip content: %w", err)
		}
	}
	if len(data) > 0x7FFFFF {
		return fmt.Errorf("cannot write message (too long): %d", len(data))
	}
	prefix := make([]byte, 4)
	prefix[0] = msg.GetID()
	mask := len(data)
	if useGzip {
		mask |= 0x800000
	}
	utils.PutUint24(prefix[1:], mask)
	(*cw.Conn).SetWriteDeadline(time.Now().Add(time.Second * time.Duration(timeout)))
	_, err = (*cw.Conn).Write(append(prefix, data...))
	if err != nil {
		return fmt.Errorf("cannot write message: %w", err)
	}
	return nil
}

func (cw *ConnWrapper) Write(timeout int, msg messages.Message) error {
	return cw.WriteEx(timeout, msg, false)
}

func (cw *ConnWrapper) Read(timeout int, types ...messages.MsgType) (messages.Message, error) {
	prefix := make([]byte, 4)
	(*cw.Conn).SetReadDeadline(time.Now().Add(time.Second * time.Duration(timeout)))
	_, err := io.ReadFull(*cw.Conn, prefix)
	if err != nil {
		return nil, fmt.Errorf("cannot read message header: %w", err)
	}
	messageType, ok := cw.handlers[prefix[0]]
	if !ok {
		return nil, fmt.Errorf("unknown message type: %d", prefix[0])
	}
	if len(types) != 0 && !slices.Contains(types, messages.MsgType(prefix[0])) {
		return nil, fmt.Errorf("unexpected message type: %d", prefix[0])
	}
	result := messageType.GetEmpty()
	mask := utils.GetUint24(prefix[1:])
	dataLen := mask & 0x7FFFFF
	if dataLen > messageType.GetMaxSize() {
		return nil, fmt.Errorf("message is too big: %d", dataLen)
	}
	data := make([]byte, dataLen)
	_, err = io.ReadFull(*cw.Conn, data)
	if err != nil {
		return nil, fmt.Errorf("cannot read message: %w", err)
	}
	useGzip := mask&0x800000 != 0
	if useGzip {
		data, err = utils.GzipDecompress(data)
		if err != nil {
			return nil, fmt.Errorf("cannot ungzip content: %w", err)
		}
	}
	err = json.Unmarshal(data, &result)
	if err != nil {
		return nil, fmt.Errorf("cannot unmarshal message: %w", err)
	}
	return result, nil
}

func (cw *ConnWrapper) Close() error {
	return (*cw.Conn).Close()
}
