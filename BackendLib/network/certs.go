package network

import (
	"crypto/rand"
	"crypto/rsa"
	"crypto/sha256"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"math/big"
	"os"
	"time"
)

const (
	emojis = `
🌀🌁🌂🌃🌄🌅🌆🌇🌈🌉🌊🌋🌌🌍🌎🌏
🌐🌑🌒🌓🌔🌕🌖🌗🌘🌙🌚🌛🌜🌝🌞🌟
🌠😆😇😈😉😊😋😌🌭🌮🌯🌰🌱🌲🌳🌴
🌵🌷🌸🌹🌺🌻😍😎😏😐😑😒🌼🌽🌾🌿
🍀🍁🍂🍃🍄🍅🍆🍇🍈🍉🍊🍋🍌🍍🍎🍏
🍐🍑🍒🍓🍔🍕🍖🍗🍘🍙🍚🍛🍜🍝🍞🍟
🍠🍡🍢🍣🍤🍥🍦🍧🍨🍩🍪🍫🍬🍭🍮🍯
🍰🍱🍲🍳🍴🍵🍶🍷🍸🍹🍺🍻🍼🍾🍿🎀
🎁🎂🎃🎄🎅🎆🎇🎈🎉🎊🎋🎌🎍🎎🎏🎐
🎑🎒🎓🎠🎡🎢🎣🎤🎥🎦🎧🎨🎩🎪🎫🎬
🎭🎮🎯🎰🎱🎲🎳🎴🎵🎶🎷🎸🎹🎺🎻🎼
🎽🎾🎿🏀🏁🏂🏃🏄🏅🏆🏇🏈🏉🏊🏋🏌
🏏🏐🏑🏒🏓🏠🏡🏢🏣🏤🏥🏦🏧🏨🏩🏪
🏫🏬🏭🏮🏯🏰🏴😚😛😜😝😞😟😠😡😢
😣😤😥😦😧😨😩😪😫😬😭😯😰😱😲😳
😴😵😶😷😸😹😺😻😼😽😾😿🙀🙁🙃🙄`
)

type CertificateManager struct {
}

func NewCertificateManager() *CertificateManager {
	return &CertificateManager{}
}

func (cg *CertificateManager) GeneratePair(certFilePath string, keyFilePath string) error {
	priv, err := rsa.GenerateKey(rand.Reader, 3072)
	if err != nil {
		return err
	}

	template := x509.Certificate{
		SerialNumber: big.NewInt(1),
		Subject:      pkix.Name{CommonName: "localhost"},
		NotBefore:    time.Now(),
		NotAfter:     time.Now().Add(100 * 365 * 24 * time.Hour),
		DNSNames:     []string{"localhost"},
	}

	derBytes, err := x509.CreateCertificate(rand.Reader, &template, &template, &priv.PublicKey, priv)
	if err != nil {
		return err
	}

	certFile, _ := os.Create(certFilePath)
	pem.Encode(certFile, &pem.Block{Type: "CERTIFICATE", Bytes: derBytes})

	keyFile, _ := os.Create(keyFilePath)
	pem.Encode(keyFile, &pem.Block{Type: "RSA PRIVATE KEY", Bytes: x509.MarshalPKCS1PrivateKey(priv)})

	return nil
}

func (cg *CertificateManager) ConvertToEmojiHash(cert *x509.Certificate, salt string) string {
	hash := sha256.Sum256(append(cert.Raw, []byte(salt)...))
	for i := 8; i < 32; i++ {
		hash[i&7] = hash[i&7] ^ hash[i]
	}
	result := make([]rune, 8)
	emojiRunes := []rune(emojis)
	for i := range 8 {
		idx := hash[i]
		idx += 1 + (idx >> 4)
		result[i] = emojiRunes[idx]
	}
	return string(result)
}

func (cg *CertificateManager) SavePEM(cert *x509.Certificate, filename string) error {
	certOut, err := os.Create(filename)
	if err != nil {
		return err
	}
	defer certOut.Close()

	return pem.Encode(certOut, &pem.Block{
		Type:  "CERTIFICATE",
		Bytes: cert.Raw,
	})
}
