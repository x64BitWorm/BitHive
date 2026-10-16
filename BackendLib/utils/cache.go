package utils

import "time"

type Cached[T any] struct {
	value      *T
	ttlSeconds int
	setAt      time.Time
}

func NewCached[T any](ttlSeconds int) *Cached[T] {
	return &Cached[T]{
		value:      nil,
		ttlSeconds: ttlSeconds,
		setAt:      time.Time{},
	}
}

func (c *Cached[T]) GetIfActual() *T {
	if c.value != nil && c.setAt.Add(time.Duration(c.ttlSeconds)*time.Second).After(time.Now()) {
		return c.value
	}
	return nil
}

func (c *Cached[T]) Set(value *T) {
	if value == nil {
		return
	}
	c.value = value
	c.setAt = time.Now()
}
