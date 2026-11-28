package encryption

import (
	"bytes"
	"crypto/rand"
	"encoding/binary"
	"encoding/hex"
	"errors"
	"os"
	"strings"
	"unilib/models/common_dto"
)

type EncryptManager struct {
	useEncryption bool
	keys          map[string]common_dto.EncryptionKeyPair
	mainKeyId     string
}

func NewEncryptManager(mainKeyId string, keysReader KeysReader) *EncryptManager {
	if keysReader == nil {
		return nil
	}
	mainKeyId = strings.ToLower(strings.TrimSpace(mainKeyId))
	keys := make(map[string]common_dto.EncryptionKeyPair)
	for id, pair := range keysReader.ListKeys() {
		keys[strings.ToLower(strings.TrimSpace(id))] = pair
	}
	if mainKeyId != "" {
		if _, ok := keys[mainKeyId]; !ok {
			return nil
		}
	}
	return &EncryptManager{
		keys:          keys,
		mainKeyId:     mainKeyId,
		useEncryption: mainKeyId != "",
	}
}

func ParseHeader(header [17]byte) *EncryptedFileHeader {
	var tmp struct {
		Magic   [4]byte
		Version byte
		KeyId   [4]byte
		FileId  [8]byte
	}

	buf := bytes.NewReader(header[:])
	err := binary.Read(buf, binary.BigEndian, &tmp)
	if err != nil {
		return nil
	}

	if string(tmp.Magic[:]) != "BHEF" || tmp.Version != 0x01 {
		return nil
	}

	return &EncryptedFileHeader{
		magic:   tmp.Magic,
		version: tmp.Version,
		keyId:   tmp.KeyId,
		fileId:  tmp.FileId,
	}
}

func (em *EncryptManager) IsEncryptionEnabled() bool {
	return em.useEncryption
}

func (em *EncryptManager) GetNewFileSize(size int64) int64 {
	if em.useEncryption {
		wholeBlockSize := int64(CRYPT_PREFIX_PER_BLOCK_SIZE + CRYPT_BLOCK_SIZE)
		blocks := size / CRYPT_BLOCK_SIZE
		tail := int64(0)
		if size%CRYPT_BLOCK_SIZE > 0 {
			tail = CRYPT_PREFIX_PER_BLOCK_SIZE + size%CRYPT_BLOCK_SIZE
		}
		return CRYPT_HEADER_SIZE + wholeBlockSize*blocks + tail
	}

	return size
}

func GetOffsetFromEncryptedFile(fileSize int64) (inOffset int64, outOffset int64) {
	if fileSize == 0 {
		return 0, 0
	}

	wholeBlockSize := int64(CRYPT_PREFIX_PER_BLOCK_SIZE + CRYPT_BLOCK_SIZE)
	blocks := (fileSize - CRYPT_HEADER_SIZE) / wholeBlockSize

	fInOffset := blocks * CRYPT_BLOCK_SIZE
	fOutOffset := blocks*wholeBlockSize + CRYPT_HEADER_SIZE

	return fInOffset, fOutOffset
}

func GetOffsetFromPlainFile(fileSize int64) (inOffset int64, outOffset int64) {
	if fileSize == 0 {
		return 0, 0
	}

	wholeBlockSize := int64(CRYPT_PREFIX_PER_BLOCK_SIZE + CRYPT_BLOCK_SIZE)
	blocks := fileSize / CRYPT_BLOCK_SIZE

	fInOffset := blocks*wholeBlockSize + CRYPT_HEADER_SIZE
	fOutOffset := blocks * CRYPT_BLOCK_SIZE

	return fInOffset, fOutOffset
}

func GetPlainSizeFromEncrypted(encSize int64) int64 {
	payload := encSize - CRYPT_HEADER_SIZE
	whole := int64(CRYPT_BLOCK_SIZE + CRYPT_PREFIX_PER_BLOCK_SIZE)
	blocks, tail := payload/whole, payload%whole
	if tail > CRYPT_PREFIX_PER_BLOCK_SIZE {
		tail -= CRYPT_PREFIX_PER_BLOCK_SIZE
	} else {
		tail = 0
	}
	return blocks*CRYPT_BLOCK_SIZE + tail
}

func (em *EncryptManager) CreateEncryptorFile(plainInputF *os.File, head *EncryptedFileHeader, offset int64) (EncryptorFile, error) {
	if (head == nil) != (offset == 0) {
		return nil, errors.New("inconsistent requirement")
	}
	if em.useEncryption {
		if head != nil && hex.EncodeToString(head.keyId[:]) != em.mainKeyId {
			return nil, errors.New("provided key rejected")
		}
		key, ok := em.keys[em.mainKeyId]
		if !ok {
			return nil, errors.New("main key not found")
		}
		var fileId []byte
		if head != nil {
			fileId = head.fileId[:]
		} else {
			fileId = make([]byte, 8)
			_, err := rand.Read(fileId)
			if err != nil {
				return nil, errors.New("entropy error")
			}
		}
		keyId, err := hex.DecodeString(em.mainKeyId)
		if err != nil {
			return nil, errors.New("mainKeyId decoding error")
		}
		plainInputInfo, err := plainInputF.Stat()
		if err != nil {
			return nil, errors.New("input file size error")
		}
		result := NewEncryptedFile(true, plainInputF, offset, plainInputInfo.Size(), keyId, key.Value, fileId)
		if result != nil {
			return result, nil
		}
		return nil, errors.New("cannot create encryptor")
	} else {
		return NewPlainFile(true, plainInputF, offset), nil
	}
}

func (em *EncryptManager) CreateDecryptorFile(plainOutputF *os.File, head *EncryptedFileHeader, offset int64, length int64) (EncryptorFile, error) {
	if head != nil {
		key, ok := em.keys[hex.EncodeToString(head.keyId[:])]
		if !ok {
			return nil, errors.New("key not found")
		}
		fileId := head.fileId[:]
		keyId := head.keyId[:]
		result := NewEncryptedFile(false, plainOutputF, offset, length, keyId, key.Value, fileId)
		if result != nil {
			return result, nil
		}
		return nil, errors.New("cannot create decryptor")
	} else {
		return NewPlainFile(false, plainOutputF, offset), nil
	}
}
