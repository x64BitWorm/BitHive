package encryption

import "unilib/models/common_dto"

const (
	CRYPT_BLOCK_SIZE            = 5 * 1024 * 1024
	CRYPT_HEADER_SIZE           = 4 + 1 + 4 + 8
	CRYPT_PREFIX_PER_BLOCK_SIZE = 12 + 16
)

type KeysReader interface {
	ListKeys() map[string]common_dto.EncryptionKeyPair
}

type EncryptorFile interface {
	Read(b []byte) (n int, err error)
	Write(b []byte) (n int, err error)
	Close() error
}

type EncryptedFileHeader struct {
	magic   [4]byte
	version byte
	EncryptionParams
}

type EncryptionParams struct {
	keyId  [4]byte
	fileId [8]byte
}
