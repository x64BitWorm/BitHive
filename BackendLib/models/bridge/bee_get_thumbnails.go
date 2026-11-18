package bridge

type BeeGetThumbnailsIn struct {
	Path  string   `json:"path"`
	Files []string `json:"files"`
}

type BeeGetThumbnailsOut struct {
	Thumbnails map[string][]byte `json:"thumbnails"`
}
