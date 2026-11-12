package encryption

import (
	"bytes"
	"crypto/aes"
	"crypto/cipher"
	"crypto/hkdf"
	"crypto/rand"
	"crypto/sha256"
	"encoding/binary"
	"errors"
	"io"
	"os"
)

type EncryptedFile struct {
	isReader     bool
	f            *os.File
	offset       int64
	blockIdx     int64
	lastBlockIdx int64
	keyId        []byte
	derivedKey   []byte
	fileId       []byte
	buf          bytes.Buffer
	skipHeader   bool
}

func NewEncryptedFile(isReader bool, f *os.File, offset int64, length int64, keyId []byte, keyValue []byte, fileId []byte) *EncryptedFile {
	if !offsetIsValid(isReader, offset) {
		return nil
	}
	derivedKey, err := hkdf.Key(sha256.New, keyValue, fileId, "BitHive", 32)
	if err != nil {
		return nil
	}
	var buf bytes.Buffer
	if isReader && offset == 0 {
		tmp := struct {
			Magic   [4]byte
			Version byte
			KeyId   [4]byte
			FileId  [8]byte
		}{
			Magic:   [4]byte{0x42, 0x48, 0x45, 0x46},
			Version: 0x01,
			KeyId:   [4]byte(keyId),
			FileId:  [8]byte(fileId),
		}
		_ = binary.Write(&buf, binary.BigEndian, tmp)
	}
	return &EncryptedFile{
		isReader:     isReader,
		f:            f,
		offset:       offset,
		blockIdx:     toBlockIdx(isReader, offset),
		lastBlockIdx: (length+CRYPT_BLOCK_SIZE-1)/CRYPT_BLOCK_SIZE - 1,
		keyId:        keyId,
		derivedKey:   derivedKey,
		fileId:       fileId,
		buf:          buf,
		skipHeader:   !isReader && offset == 0,
	}
}

func (pf *EncryptedFile) Read(b []byte) (n int, err error) {
	if pf.isReader {
		for pf.buf.Len() < len(b) {
			result, err := pf.appendBlock()
			if err != nil {
				return 0, errors.New("append block failed")
			}
			if !result {
				break
			}
		}
		return pf.buf.Read(b)
	} else {
		return 0, errors.ErrUnsupported
	}
}

func (pf *EncryptedFile) appendBlock() (bool, error) {
	block, _ := aes.NewCipher(pf.derivedKey)
	gcm, _ := cipher.NewGCM(block)
	buf := make([]byte, CRYPT_BLOCK_SIZE)
	n, err := io.ReadFull(pf.f, buf)
	if err != io.EOF && err != io.ErrUnexpectedEOF {
		return false, err
	}
	if n > 0 {
		nonce := make([]byte, 12)
		_, err := rand.Read(nonce)
		if err != nil {
			return false, err
		}

		aadBytes := pf.getAad()
		ct := gcm.Seal(nil, nonce, buf[:n], aadBytes)

		pf.buf.Write(nonce)
		pf.buf.Write(ct)
		pf.blockIdx++
		return true, nil
	}
	return false, nil
}

func (pf *EncryptedFile) Write(b []byte) (n int, err error) {
	if pf.isReader {
		return 0, errors.ErrUnsupported
	} else {
		pf.buf.Write(b)
		if pf.skipHeader {
			if pf.buf.Len() >= CRYPT_HEADER_SIZE {
				header := make([]byte, CRYPT_HEADER_SIZE)
				io.ReadFull(&pf.buf, header)
				pf.skipHeader = false
			} else {
				return len(b), nil
			}
		}
		for pf.buf.Len() >= CRYPT_PREFIX_PER_BLOCK_SIZE+CRYPT_BLOCK_SIZE {
			if err := pf.flushBlock(); err != nil {
				return 0, err
			}
		}
		return len(b), nil
	}
}

func (pf *EncryptedFile) flushBlock() error {
	buf := make([]byte, min(pf.buf.Len(), CRYPT_PREFIX_PER_BLOCK_SIZE+CRYPT_BLOCK_SIZE))
	n, _ := io.ReadFull(&pf.buf, buf)
	if n > 12 {
		nonce := buf[:12]
		block, _ := aes.NewCipher(pf.derivedKey)
		gcm, _ := cipher.NewGCM(block)

		aadBytes := pf.getAad()
		ct, err := gcm.Open(nil, nonce, buf[12:], aadBytes)
		if err != nil {
			return err
		}
		_, err = pf.f.Write(ct)
		if err != nil {
			return err
		}
		pf.blockIdx++
	}
	return nil
}

func (pf *EncryptedFile) Close() error {
	if !pf.isReader {
		if err := pf.flushBlock(); err != nil {
			return err
		}
		if pf.buf.Len() > 0 {
			return errors.New("trailing garbage")
		}
		if pf.blockIdx != pf.lastBlockIdx+1 {
			return errors.New("final block missing")
		}
	}
	return pf.f.Close()
}

func (pf *EncryptedFile) getAad() []byte {
	aad := pf.blockIdx
	if pf.blockIdx == pf.lastBlockIdx {
		aad |= 1 << 62
	}
	aadBytes := make([]byte, 8)
	binary.LittleEndian.PutUint64(aadBytes, uint64(aad))
	return aadBytes
}

func toBlockIdx(isReader bool, offset int64) int64 {
	if offset == 0 {
		return 0
	}

	if isReader {
		return (offset - CRYPT_HEADER_SIZE) / (CRYPT_BLOCK_SIZE + CRYPT_PREFIX_PER_BLOCK_SIZE)
	} else {
		return offset / CRYPT_BLOCK_SIZE
	}
}

func offsetIsValid(isReader bool, offset int64) bool {
	if offset == 0 {
		return true
	}

	if isReader {
		if (offset-CRYPT_HEADER_SIZE)%(CRYPT_BLOCK_SIZE+CRYPT_PREFIX_PER_BLOCK_SIZE) == 0 {
			return true
		}
	} else {
		if offset%CRYPT_BLOCK_SIZE == 0 {
			return true
		}
	}

	return false
}
