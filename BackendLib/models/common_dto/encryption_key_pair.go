package common_dto

import "time"

type EncryptionKeyPair struct {
	Id        string
	CreatedAt time.Time
	Value     []byte
}
