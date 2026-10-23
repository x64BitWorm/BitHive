package bridge

type GeneralStatusOut struct {
	Active     bool `json:"active"`
	IsWritable bool `json:"isWritable"`
}

type ContentStatusOut struct {
	ContentSize  int64 `json:"contentSize"`
	ContentFiles int   `json:"contentFiles"`
}
