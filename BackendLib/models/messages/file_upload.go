package messages

type FileUploadMsg struct {
	// Stage 1
	FileType    string
	FileValue   string
	IsEncrypted bool
	FileSize    int64

	// Stage 2
	Header   [17]byte
	Accepted bool
	Offset   int64
}

func (*FileUploadMsg) GetID() byte {
	return byte(MsgFileUpload)
}
func (*FileUploadMsg) GetEmpty() Message {
	return &FileUploadMsg{}
}
func (*FileUploadMsg) GetMaxSize() int {
	return 2048
}
