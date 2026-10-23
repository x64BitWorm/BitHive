package bridge

type CommandIn struct {
	Command string   `json:"command"`
	Args    []string `json:"args,omitempty"`
}

type CommandOut struct {
	Output string `json:"output"`
	Failed bool   `json:"failed"`
}
