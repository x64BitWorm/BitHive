package bridge

import "time"

type BeeKeysCommandIn struct {
	Command    string `json:"command"` // list, add, remove
	BeeKeyPair `json:"key"`
}

type BeeKeyPair struct {
	Id        string     `json:"id"`
	Value     string     `json:"value"`
	CreatedAt *time.Time `json:"createdAt"`
}

type BeeKeysCommandOut struct {
	Keys     []BeeKeyPair `json:"keys"`
	ErrorOut `json:"error"`
}
