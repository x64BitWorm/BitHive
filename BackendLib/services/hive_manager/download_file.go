package hive_manager

import (
	"errors"
	"fmt"
	"io"
	"os"
	"time"
	"unilib/models/messages"
	"unilib/network"
	"unilib/services/encryption"
	"unilib/storage"
)

const (
	flowDownloadFilesBufferBytes = 128 * 1024
)

type DownloadFile struct{}

func (p *DownloadFile) GetInfo() network.ProcessorInfo {
	return network.ProcessorInfo{
		Slug:     "DownloadFile",
		NeedAuth: true,
		Managed:  false,
	}
}

func (p *DownloadFile) Process(cw *network.ConnWrapper, prCtx ProcessorContext) (*network.Processor[ProcessorContext], error) {
	device := prCtx.Hive.Db.FindDevice(prCtx.DeviceId, nil)
	if device == nil {
		return nil, fmt.Errorf("cannot find device")
	}

	for {
		msg, err := cw.Read(2, messages.MsgFileUpload, messages.MsgTypeStatusFlag)
		if err != nil {
			return nil, fmt.Errorf("cannot read message: %w", err)
		}
		var answer *messages.FileUploadMsg
		switch m := msg.(type) {
		case *messages.FileUploadMsg:
			answer = m
		case *messages.StatusFlag:
			if m.Status != messages.StatusFinish {
				return nil, fmt.Errorf("unknown status flag")
			}
			return nil, nil
		default:
			return nil, fmt.Errorf("wrong answer payload")
		}

		err = p.downloadOneFile(prCtx.Hive, cw, device, answer)
		if err != nil {
			return nil, fmt.Errorf("unable to download file: %w", err)
		}
	}
}

func (p *DownloadFile) downloadOneFile(
	hive *HiveManager,
	cw *network.ConnWrapper,
	device *storage.Device,
	downloadReq *messages.FileUploadMsg) error {
	var filePath *string
	var err error
	accepted := true
	if downloadReq.FileType == "path" {
		filePath = hive.HasPathAccess(downloadReq.FileValue, device)
		if filePath == nil {
			accepted = false
		}
	}

	var fileInfo os.FileInfo
	if accepted && filePath != nil {
		fileInfo, err = os.Stat(*filePath)
		if err != nil {
			accepted = false
		}
	}

	if !accepted || filePath == nil {
		err = cw.Write(2, &messages.FileUploadMsg{
			FileType:  downloadReq.FileType,
			FileValue: downloadReq.FileValue,
			Accepted:  false,
		})
		return fmt.Errorf("file not accepted")
	}

	buf := make([]byte, flowDownloadFilesBufferBytes)
	f, err := os.Open(*filePath)
	if err != nil {
		return fmt.Errorf("cannot open file: %w", err)
	}
	defer f.Close()

	header := make([]byte, encryption.CRYPT_HEADER_SIZE)
	_, err = io.ReadFull(f, header)
	if err != nil && !errors.Is(err, io.ErrUnexpectedEOF) && !errors.Is(err, io.EOF) {
		return fmt.Errorf("cannot read header: %w", err)
	}
	offset := downloadReq.Offset
	if encryption.ParseHeader([17]byte(header)) != nil {
		fInOffset, _ := encryption.GetOffsetFromPlainFile(offset)
		offset = fInOffset
	}

	fileSize := fileInfo.Size()
	err = cw.Write(2, &messages.FileUploadMsg{
		FileType:  downloadReq.FileType,
		FileValue: downloadReq.FileValue,
		FileSize:  fileSize,
		Accepted:  true,
		Header:    [17]byte(header),
	})
	if err != nil {
		return fmt.Errorf("cannot send file info: %w", err)
	}

	_, err = f.Seek(offset, io.SeekStart)
	if err != nil {
		return fmt.Errorf("cannot seek file contents: %w", err)
	}

	for {
		count, err := f.Read(buf)
		if err != nil {
			if errors.Is(err, io.EOF) {
				break
			}
			return fmt.Errorf("cannot read bytes portion: %w", err)
		}

		(*cw.Conn).SetWriteDeadline(time.Now().Add(1 * time.Second))
		_, err = (*cw.Conn).Write(buf[:count])
		if err != nil {
			return fmt.Errorf("cannot write bytes portion: %w", err)
		}
	}

	return nil
}
