package encryption

import (
	"errors"
	"os"
)

type PlainFile struct {
	isReader bool
	plainF   *os.File
	offset   int64
}

func NewPlainFile(isReader bool, plainF *os.File, offset int64) *PlainFile {
	return &PlainFile{
		isReader: isReader,
		plainF:   plainF,
		offset:   offset,
	}
}

func (pf *PlainFile) Read(b []byte) (n int, err error) {
	if pf.isReader {
		return pf.plainF.Read(b)
	} else {
		return 0, errors.ErrUnsupported
	}
}

func (pf *PlainFile) Write(b []byte) (n int, err error) {
	if pf.isReader {
		return 0, errors.ErrUnsupported
	} else {
		return pf.plainF.Write(b)
	}
}

func (pf *PlainFile) Close() error {
	return pf.plainF.Close()
}
