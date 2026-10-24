package network

import (
	"crypto/tls"
	"crypto/x509"
	"fmt"
	"log"
	"net"
	"unilib/utils"
)

type ProcessorFunc func(net.Conn) error

type TlsServer struct {
	CertFilePath        string
	KeyFilePath         string
	MaxConcurrency      int
	ConnectionProcessor ProcessorFunc

	lst      net.Listener
	closed   bool
	leafCert *x509.Certificate
}

func NewTlsServer(certFile, keyFile string, maxConcurrency int, connectionProcessor ProcessorFunc) *TlsServer {
	return &TlsServer{
		CertFilePath:        certFile,
		KeyFilePath:         keyFile,
		MaxConcurrency:      maxConcurrency,
		ConnectionProcessor: connectionProcessor,
	}
}

func (ts *TlsServer) Serve(iface string, port int16) error {
	cert, err := tls.LoadX509KeyPair(ts.CertFilePath, ts.KeyFilePath)
	if err != nil {
		return err
	}

	ts.leafCert = cert.Leaf
	config := &tls.Config{
		Certificates: []tls.Certificate{cert},
		MinVersion:   tls.VersionTLS12,
		//ClientAuth:   tls.RequireAndVerifyClientCert,
	}

	ts.lst, err = tls.Listen("tcp", fmt.Sprintf("%s:%d", iface, port), config)
	if err != nil {
		return err
	}

	concurrencySem := make(chan struct{}, ts.MaxConcurrency)
	go func() {
		for !ts.closed {
			conn, err := ts.lst.Accept()
			if err != nil {
				log.Printf("[HIVE][TLS_SERVER] error during accepting - %s\n", err.Error())
				continue
			}

			go func() {
				defer utils.TryRecover()
				concurrencySem <- struct{}{}
				defer func() { <-concurrencySem }()

				if err := ts.ConnectionProcessor(conn); err != nil {
					log.Printf("[HIVE][TLS_SERVER] error during processing - %s\n", err.Error())
				}
			}()
		}
	}()

	return nil
}

func (ts *TlsServer) GetCertificate() *x509.Certificate {
	return ts.leafCert
}

func (ts *TlsServer) Stop() error {
	ts.closed = true
	return ts.lst.Close()
}
