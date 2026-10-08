package network

import (
	"crypto/tls"
	"crypto/x509"
	"fmt"
	"net"
	"os"
	"time"
)

type TlsClient struct {
	CertFilePath string
}

func NewTlsClient(certFile string) *TlsClient {
	return &TlsClient{
		CertFilePath: certFile,
	}
}

func (ts *TlsClient) Connect(ipPort string, insecure bool) (net.Conn, *x509.Certificate, error) {
	var certPool *x509.CertPool = nil

	if !insecure {
		certPEM, err := os.ReadFile(ts.CertFilePath)
		if err != nil {
			return nil, nil, err
		}

		certPool = x509.NewCertPool()
		if ok := certPool.AppendCertsFromPEM(certPEM); !ok {
			return nil, nil, err
		}
	}

	config := &tls.Config{
		InsecureSkipVerify: insecure,
		RootCAs:            certPool,
		ServerName:         "localhost",
	}

	dialer := &net.Dialer{
		Timeout: 3 * time.Second,
	}

	conn, err := tls.DialWithDialer(dialer, "tcp", ipPort, config)
	if err != nil {
		return nil, nil, err
	}
	if conn == nil {
		return nil, nil, fmt.Errorf("unable to create connection")
	}

	cert := conn.ConnectionState().PeerCertificates[0]
	return conn, cert, nil
}
