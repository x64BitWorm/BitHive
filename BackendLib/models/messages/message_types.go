package messages

type MsgType byte

const (
	MsgTypeInitialHello         MsgType = 1
	MsgTypeStatusFlag           MsgType = 2
	MsgTypeSimpleRequest        MsgType = 3
	MsgTypeDeviceBackupSettings MsgType = 4
	MsgTypeSignal               MsgType = 5
	MsgTypeFileTree             MsgType = 6
	MsgFileUpload               MsgType = 7
	MsgTypeListTree             MsgType = 8
	MsgTypeGetThumbnails        MsgType = 9
)
