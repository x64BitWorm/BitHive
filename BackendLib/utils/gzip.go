package utils

import (
	"bytes"
	"compress/gzip"
	"fmt"
	"io"
)

func GzipCompress(data []byte) ([]byte, error) {
	var buf bytes.Buffer
	zw := gzip.NewWriter(&buf)

	if _, err := zw.Write(data); err != nil {
		return nil, err
	}

	if err := zw.Close(); err != nil {
		return nil, err
	}

	return buf.Bytes(), nil
}

func GzipDecompress(data []byte) ([]byte, error) {
	reader := bytes.NewReader(data)
	zr, err := gzip.NewReader(reader)
	if err != nil {
		return nil, err
	}
	defer zr.Close()

	data, err = io.ReadAll(io.LimitReader(zr, (16<<20)+1))
	if err != nil {
		return nil, err
	}
	if len(data) > 16<<20 {
		return nil, fmt.Errorf("decompressed content too big")
	}
	return data, nil
}
