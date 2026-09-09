package bridge

type GeneralStatusOut struct {
	Active     bool `json:"active"`
	IsWritable bool `json:"isWritable"`
}
