package network

import (
	"bytes"
	"encoding/gob"
	"fmt"
	"net"
	"sync"
	"time"
)

type Message struct {
	Type  string
	Label string
}

type UdpAgent struct {
	conn       *net.UDPConn
	listenPort int16
	mu         sync.Mutex
}

func NewUdpAgent(port int16) *UdpAgent {
	return &UdpAgent{
		listenPort: port,
	}
}

func (ua *UdpAgent) FindEndpoint(label string) (string, error) {
	localAddr, err := net.ResolveUDPAddr("udp", ":0")
	if err != nil {
		return "", err
	}

	conn, err := net.ListenUDP("udp", localAddr)
	if err != nil {
		return "", err
	}
	defer conn.Close()

	_ = conn.SetWriteBuffer(256)
	broadcastAddr, err := net.ResolveUDPAddr("udp", fmt.Sprintf("255.255.255.255:%d", ua.listenPort))
	if err != nil {
		return "", err
	}

	msg := Message{
		Type:  "discovery",
		Label: label,
	}

	var buf bytes.Buffer
	enc := gob.NewEncoder(&buf)
	if err := enc.Encode(msg); err != nil {
		return "", err
	}

	_, err = conn.WriteToUDP(buf.Bytes(), broadcastAddr)
	if err != nil {
		return "", err
	}

	conn.SetReadDeadline(time.Now().Add(3 * time.Second))

	responseBuf := make([]byte, 256)
	n, remoteAddr, err := conn.ReadFromUDP(responseBuf)
	if err != nil {
		return "", err
	}

	var response Message
	dec := gob.NewDecoder(bytes.NewReader(responseBuf[:n]))
	if err := dec.Decode(&response); err != nil {
		return "", err
	}

	if response.Type != "response" || response.Label != label {
		return "", fmt.Errorf("invalid response")
	}

	return remoteAddr.IP.String(), nil
}

func (ua *UdpAgent) StartListener(label string) error {
	if ua.conn != nil {
		return nil
	}

	addr, err := net.ResolveUDPAddr("udp", fmt.Sprintf(":%d", ua.listenPort))
	if err != nil {
		return err
	}

	ua.conn, err = net.ListenUDP("udp", addr)
	if err != nil {
		return err
	}

	go ua.handleMessages(label)
	return nil
}

func (ua *UdpAgent) handleMessages(myLabel string) {
	buffer := make([]byte, 256)

	for {
		ua.mu.Lock()
		conn := ua.conn
		ua.mu.Unlock()

		if conn == nil {
			break
		}

		conn.SetReadDeadline(time.Now().Add(1 * time.Second))
		n, remoteAddr, err := conn.ReadFromUDP(buffer)
		if err != nil {
			continue
		}

		var msg Message
		dec := gob.NewDecoder(bytes.NewReader(buffer[:n]))
		if err := dec.Decode(&msg); err != nil {
			continue
		}

		if msg.Type == "discovery" && msg.Label == myLabel {
			response := Message{
				Type:  "response",
				Label: myLabel,
			}

			var respBuf bytes.Buffer
			enc := gob.NewEncoder(&respBuf)
			if err := enc.Encode(response); err != nil {
				continue
			}

			ua.mu.Lock()
			if ua.conn != nil {
				ua.conn.WriteToUDP(respBuf.Bytes(), remoteAddr)
			}
			ua.mu.Unlock()
		}
	}
}

func (ua *UdpAgent) StopListener() error {
	ua.mu.Lock()
	defer ua.mu.Unlock()

	if ua.conn != nil {
		err := ua.conn.Close()
		ua.conn = nil
		return err
	}
	return nil
}
