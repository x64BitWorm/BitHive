package messages

type GetThumbnailsMsg struct {
	Path       string
	Files      []string
	Thumbnails map[string][]byte
}

func (*GetThumbnailsMsg) GetID() byte {
	return byte(MsgTypeGetThumbnails)
}
func (*GetThumbnailsMsg) GetEmpty() Message {
	return &GetThumbnailsMsg{}
}
func (*GetThumbnailsMsg) GetMaxSize() int {
	return 256 * 1024
}
