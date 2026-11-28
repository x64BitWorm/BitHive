package hive_manager

import (
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"
	"time"
	"unilib/models"
	"unilib/models/common_dto"
	"unilib/models/messages"
	"unilib/network"
	"unilib/services/encryption"
	"unilib/utils"
)

type UploadFile struct{}

func (p *UploadFile) GetInfo() network.ProcessorInfo {
	return network.ProcessorInfo{
		Slug:     "UploadFile",
		NeedAuth: true,
		Managed:  false,
	}
}

func (p *UploadFile) Process(cw *network.ConnWrapper, prCtx ProcessorContext) (*network.Processor[ProcessorContext], error) {
	profile, err := prCtx.Hive.Db.GetDeviceBackupSettings(*prCtx.DeviceId)
	if err != nil {
		return nil, fmt.Errorf("cannot find backup settings: %w", err)
	}

	if prCtx.Hive.config.UploadBlocked {
		return nil, fmt.Errorf("uploading blocked (content folder size limit?)")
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

		err = p.uploadOneFile(cw, prCtx.Hive.config, profile, answer)
		if err != nil {
			return nil, fmt.Errorf("unable to upload file: %w", err)
		}

		prCtx.Hive.Db.UpdateDeviceLastUploadDate(*prCtx.DeviceId, time.Now())
		if prCtx.Hive.backupManager != nil {
			prCtx.Hive.backupManager.NotifyAboutNewFiles()
		}
	}
}

func (p *UploadFile) uploadOneFile(cw *network.ConnWrapper,
	config *models.HiveConfig[ProcessorContext],
	profile *common_dto.DeviceBackupSettings,
	uploadReq *messages.FileUploadMsg) error {
	filePath := p.getOutputFilePath(config, profile, uploadReq)
	if filePath == nil {
		return fmt.Errorf("unable to find destination folder")
	}

	if strings.HasSuffix(*filePath, ".btat") {
		return fmt.Errorf("cannot receive BTAT file")
	}

	_, err := os.Stat(*filePath)
	if !errors.Is(err, os.ErrNotExist) {
		err = cw.Write(2, &messages.FileUploadMsg{
			Accepted: false,
			Offset:   0,
		})
		if err != nil {
			return fmt.Errorf("cannot send file info: %w", err)
		}
		return nil
	}

	f, size, remain, header, err := p.prepareOutputFile(*filePath, uploadReq)
	if err != nil {
		return fmt.Errorf("cannot open file for writing: %w", err)
	}
	defer f.Close()

	err = cw.Write(2, &messages.FileUploadMsg{
		Accepted: true,
		Offset:   size,
		Header:   header,
	})
	if err != nil {
		return fmt.Errorf("cannot send file info: %w", err)
	}

	buf := make([]byte, 128*1024)
	for remain > 0 {
		(*cw.Conn).SetReadDeadline(time.Now().Add(1 * time.Second))
		count, err := (*cw.Conn).Read(buf)
		if err != nil {
			return fmt.Errorf("cannot read bytes portion: %w", err)
		}

		if count == 0 {
			break
		}

		_, err = f.Write(buf[:count])
		if err != nil {
			return fmt.Errorf("cannot write bytes portion: %w", err)
		}

		remain -= int64(count)
	}

	f.Close()
	return p.finalizeOutputFile(*filePath)
}

func (p *UploadFile) getOutputFilePath(
	config *models.HiveConfig[ProcessorContext],
	profile *common_dto.DeviceBackupSettings,
	uploadReq *messages.FileUploadMsg) *string {
	var result string

	if !utils.IsPathSafe(uploadReq.FileValue) {
		return nil
	}

	if uploadReq.FileType == "instant" {
		result = filepath.Join(config.InstantPath, filepath.Base(uploadReq.FileValue))
	} else {
		rule := profile.FindRule(uploadReq.FileType, uploadReq.FileValue)
		if rule == nil {
			return nil
		}

		result = filepath.Join(config.ContentPath, profile.RootFolder, rule.ToHivePath(uploadReq.FileValue))
	}

	return &result
}

func (p *UploadFile) prepareOutputFile(filePath string, uploadReq *messages.FileUploadMsg) (f *os.File, size int64, remain int64, header [17]byte, err error) {
	tempFilePath := filePath + ".btat"
	fileInfo, err := os.Stat(tempFilePath)
	if err == nil && fileInfo.Size() < encryption.CRYPT_HEADER_SIZE {
		err = os.ErrNotExist
	}

	dir := filepath.Dir(filePath)
	if err := os.MkdirAll(dir, 0755); err != nil {
		return nil, 0, 0, header, fmt.Errorf("cannot create dirs for temp file: %w", err)
	}

	if err == nil {
		file, err := os.OpenFile(tempFilePath, os.O_RDWR|os.O_CREATE, 0644)
		if err != nil {
			return nil, 0, 0, header, fmt.Errorf("cannot open temp file for append: %w", err)
		}

		size = fileInfo.Size()
		offset := int64(0)
		if uploadReq.IsEncrypted {
			_, offset = encryption.GetOffsetFromEncryptedFile(size)
		} else {
			_, offset = encryption.GetOffsetFromPlainFile(size)
		}
		remain = uploadReq.FileSize - offset
		_, err = io.ReadFull(file, header[:])
		if err != nil && !errors.Is(err, io.ErrUnexpectedEOF) {
			return nil, 0, 0, header, fmt.Errorf("cannot read header: %w", err)
		}

		file.Seek(offset, io.SeekStart)
		return file, size, remain, header, nil
	} else if errors.Is(err, os.ErrNotExist) {
		file, err := os.Create(tempFilePath)
		if err != nil {
			return nil, 0, 0, header, fmt.Errorf("cannot open new file: %w", err)
		}

		return file, 0, uploadReq.FileSize, header, nil
	}

	return nil, 0, 0, header, fmt.Errorf("cannot open file: %w", err)
}

func (p *UploadFile) finalizeOutputFile(filePath string) error {
	return os.Rename(filePath+".btat", filePath)
}
