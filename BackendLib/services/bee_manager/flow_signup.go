package bee_manager

import (
	"crypto/rand"
	"fmt"
	"log"
	"net"
	mbm "unilib/models/bee_manager"
	"unilib/models/messages"
	"unilib/network"
)

func (bm *BeeManager) FlowSignup() error {
	if bm.hiveAddress == nil {
		return fmt.Errorf("hive address not specified")
	}
	client := network.NewTlsClient(bm.fileCertPath)
	conn, cert, err := client.Connect(*bm.hiveAddress, true)
	if err != nil {
		return fmt.Errorf("cannot init client: %w", err)
	}
	defer conn.Close()
	cw := network.NewConnWrapper(&conn, bm.buildConnWrapperHandlers())

	log.Printf("Attempt to Signup\n")
	if bm.IsHiveAdded() {
		return fmt.Errorf("hive already added")
	}

	token := rand.Text()
	err = cw.Write(1, &messages.InitialHello{
		ProcessorSlug: "Signup",
		Fields: map[string]string{
			"TOKEN": token,
		},
	})
	if err != nil {
		return fmt.Errorf("cannot send initialHello: %w", err)
	}

	cm := network.NewCertificateManager()
	secret := cm.ConvertToEmojiHash(cert, token)
	status := messages.StatusSuccess
	if !bm.signupCallback(secret) {
		status = messages.StatusFail
	}

	err = cw.Write(1, &messages.StatusFlag{
		Status: status,
	})
	if err != nil {
		return fmt.Errorf("cannot send StatusFlag: %w", err)
	}

	msg, err := cw.Read(20, messages.MsgTypeStatusFlag)
	if err != nil {
		return fmt.Errorf("cannot parse answer: %w", err)
	}
	switch m := msg.(type) {
	case *messages.StatusFlag:
		if m.Status != messages.StatusSuccess {
			log.Printf("Signup failed: %s\n", "Rejected by Hive")
			return fmt.Errorf("unsuccessful signup")
		}
	default:
		return fmt.Errorf("wrong message type")
	}

	if status != messages.StatusSuccess {
		log.Printf("Signup failed: %s\n", "Rejected by user")
		return fmt.Errorf("unsuccessful signup")
	}

	err = cm.SavePEM(cert, bm.fileCertPath)
	if err != nil {
		return fmt.Errorf("cannot save pub cert: %w", err)
	}

	err = bm.db.SetSetting(mbm.SettingToken, token)
	if err != nil {
		return fmt.Errorf("cannot save token: %w", err)
	}
	host, _, err := net.SplitHostPort(*bm.hiveAddress)
	err = bm.db.SetSetting(mbm.SettingHiveAddress, host)
	if err != nil {
		return fmt.Errorf("cannot save bee_address: %w", err)
	}

	log.Printf("Signup success\n")
	return nil
}
