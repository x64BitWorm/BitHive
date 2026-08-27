package services

import (
	"sync"
)

type SignalCallback func(token string)

type SignupManager struct {
	signalCB SignalCallback

	mu   sync.Mutex
	cond *sync.Cond

	requestInProgress bool
	result            bool
}

func NewSignupManager(scb SignalCallback) *SignupManager {
	result := &SignupManager{
		signalCB: scb,
	}
	result.cond = sync.NewCond(&result.mu)
	return result
}

func (s *SignupManager) NewRequest(token string) bool {
	s.mu.Lock()
	defer s.mu.Unlock()

	if s.requestInProgress {
		return false
	}

	s.requestInProgress = true
	go s.signalCB(token)
	for s.requestInProgress {
		s.cond.Wait()
	}

	return s.result
}

func (s *SignupManager) ProcessRequest(result bool) {
	s.mu.Lock()
	defer s.mu.Unlock()

	s.result = result
	s.requestInProgress = false
	s.cond.Signal()
}

func (s *SignupManager) Terminate() {
	s.mu.Lock()
	defer s.mu.Unlock()

	if !s.requestInProgress {
		return
	}

	s.result = false
	s.requestInProgress = false
	s.cond.Broadcast()
}
