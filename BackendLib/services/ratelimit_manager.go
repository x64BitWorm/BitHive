package services

import (
	"sync"
	"time"
)

type userInfo struct {
	lastBlock int64
	count     int
}

type SectionLimit struct {
	Bound time.Duration
	Count int

	users map[string]*userInfo
}

func (sl *SectionLimit) GetCurrentBlock() int64 {
	return time.Now().Unix() / int64(sl.Bound.Seconds())
}

type RatelimitManager struct {
	mtx           sync.Mutex
	sectionLimits map[string]SectionLimit
}

func NewRatelimitManager(sectionLimits map[string]SectionLimit) *RatelimitManager {
	for k, v := range sectionLimits {
		if v.Bound < time.Second {
			panic("sub-second bounds not supported")
		}
		v.users = make(map[string]*userInfo)
		sectionLimits[k] = v
	}
	return &RatelimitManager{
		sectionLimits: sectionLimits,
	}
}

func (rl *RatelimitManager) Allow(section string, user string) bool {
	rl.mtx.Lock()
	defer rl.mtx.Unlock()

	s, ok := rl.sectionLimits[section]
	if !ok {
		return false
	}

	currentBlock := s.GetCurrentBlock()
	u, ok := s.users[user]
	if !ok {
		u = &userInfo{
			lastBlock: currentBlock,
		}
		s.users[user] = u
	}

	if u.lastBlock == currentBlock {
		if u.count >= s.Count {
			return false
		}
		u.count++
	} else {
		u.lastBlock = currentBlock
		u.count = 1
	}

	return true
}
