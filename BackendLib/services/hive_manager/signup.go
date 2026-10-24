package hive_manager

import (
	"fmt"
	"log"
	"math/rand/v2"
	"strconv"
	"time"
	"unilib/models/messages"
	"unilib/network"
)

type Signup struct{}

func (p *Signup) GetInfo() network.ProcessorInfo {
	return network.ProcessorInfo{
		Slug:     "Signup",
		NeedAuth: false,
		Managed:  false,
	}
}

func (p *Signup) Process(cw *network.ConnWrapper, prCtx ProcessorContext) (*network.Processor[ProcessorContext], error) {
	if prCtx.Hive.signupTill == nil || time.Now().After(*prCtx.Hive.signupTill) {
		return nil, nil
	}

	cm := network.NewCertificateManager()
	cert := prCtx.Hive.server.GetCertificate()

	log.Printf("Attempt to Signup\n")
	token := prCtx.Fields["TOKEN"]
	secret := cm.ConvertToEmojiHash(cert, token)
	status := messages.StatusSuccess
	if !prCtx.Hive.signupCallback(secret, prCtx.RemoteAddr.String()) {
		status = messages.StatusFail
	}

	err := cw.Write(1, &messages.StatusFlag{
		Status: status,
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send StatusFlag: %w", err)
	}

	msg, err := cw.Read(20, messages.MsgTypeStatusFlag)
	if err != nil {
		return nil, fmt.Errorf("cannot parse answer: %w", err)
	}
	switch m := msg.(type) {
	case *messages.StatusFlag:
		if m.Status != messages.StatusSuccess {
			log.Printf("Signup failed: %s\n", "Rejected by Bee")
			return nil, fmt.Errorf("unsuccessful signup")
		}
	default:
		return nil, fmt.Errorf("wrong message type")
	}

	if status != messages.StatusSuccess {
		log.Printf("Signup failed: %s\n", "Rejected by user")
		return nil, fmt.Errorf("unsuccessful signup")
	}

	deviceName := "Device" + strconv.Itoa(rand.IntN(10000)+10000)
	_, err = prCtx.Hive.Db.AddDevice(token, deviceName)
	if err != nil {
		return nil, fmt.Errorf("cannot save device: %w", err)
	}

	log.Printf("Signup success\n")
	return nil, nil
}
