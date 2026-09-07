package bee_manager

import (
	"context"
	"sync"
	"unilib/models/bridge"
)

type SyncProcessingStateOut struct {
	Progress *bridge.SyncStatusMessage `json:"progress"`
	Result   *bridge.SyncTreeOut       `json:"result"`
}

type SyncProcessingState struct {
	InProgress     bool
	SyncFlowCancel context.CancelFunc
	Mu             sync.Mutex
	Cond           *sync.Cond

	OutState SyncProcessingStateOut
}
