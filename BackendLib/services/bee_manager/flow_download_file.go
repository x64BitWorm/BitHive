package bee_manager

import (
	"context"
	"errors"
	"fmt"
	"log"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"
	"unilib/models/bridge"
	"unilib/models/common_dto"
	"unilib/models/messages"
	"unilib/network"
	"unilib/utils"

	"golang.org/x/sync/errgroup"
)

const (
	flowDownloadFilesBufferBytes = 128 * 1024
)

func (bm *BeeManager) FlowDownloadFiles(ctx context.Context, files []common_dto.UnifiedFile, onMessage func(message bridge.SyncStatusMessage)) ([]common_dto.UnifiedFileInfo, error) {
	taskChan := make(chan common_dto.UnifiedFile, flowUploadFilesConcurrency)
	go func() {
		for _, file := range files {
			select {
			case <-ctx.Done():
				return
			default:
			}
			taskChan <- file
		}
		defer close(taskChan)
	}()

	result := make([]common_dto.UnifiedFileInfo, 0, len(files))
	var downloadedSize int64 = 0
	var resultMtx sync.Mutex

	profile, err := bm.FlowGetBackupProfile()
	if err != nil {
		return nil, fmt.Errorf("cannot get backup profile: %w", err)
	}

	var eg errgroup.Group
	for range flowUploadFilesConcurrency {
		eg.Go(func() error {
			var cw *network.ConnWrapper
			for {
				select {
				case <-ctx.Done():
					return nil
				default:
				}

				if cw == nil {
					newCw, err := bm.createAuthClient("DownloadFile")
					if err != nil {
						return fmt.Errorf("cannot init client: %w", err)
					}
					cw = newCw
				}

				task, ok := <-taskChan
				if !ok {
					break
				}

				downloadedFile, err := bm.flowDownloadFile(ctx, cw, task, profile)
				if err != nil {
					log.Printf("[BEE][DOWNLOAD_FILE] error during upload - %s, file %s\n", err.Error(), task.Value)
					cw.Close()
					cw = nil
					continue
				}

				resultMtx.Lock()
				result = append(result, *downloadedFile)
				downloadedSize += downloadedFile.Size
				if onMessage != nil {
					onMessage(bridge.SyncStatusMessage{
						Files:      len(result),
						FilesTotal: len(files),
						Size:       downloadedSize,
					})
				}
				resultMtx.Unlock()
			}

			if cw != nil {
				defer cw.Close()
				_ = cw.Write(2, &messages.StatusFlag{
					Status: messages.StatusFinish,
				})
			}

			return nil
		})
	}
	if err := eg.Wait(); err != nil {
		return result, fmt.Errorf("error during processing one of files: %w", err)
	}

	return result, nil
}

func (bm *BeeManager) flowDownloadFile(ctx context.Context, cw *network.ConnWrapper, file common_dto.UnifiedFile, profile *messages.DeviceBackupSettingsMsg) (*common_dto.UnifiedFileInfo, error) {
	filePath := bm.getOutputFilePath(file, profile)
	if filePath == nil {
		return nil, fmt.Errorf("unable to find destination folder")
	}

	if strings.HasSuffix(*filePath, ".btat") {
		return nil, fmt.Errorf("cannot receive BTAT file")
	}

	_, err := os.Stat(*filePath)
	if !errors.Is(err, os.ErrNotExist) {
		return nil, fmt.Errorf("file already exists")
	}

	f, offset, err := bm.prepareOutputFile(*filePath)
	if err != nil {
		return nil, fmt.Errorf("cannot open file for writing: %w", err)
	}
	defer f.Close()

	err = cw.Write(2, &messages.FileUploadMsg{
		FileType:  file.Type,
		FileValue: file.Value,
		Offset:    offset,
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send file info: %w", err)
	}

	msg, err := cw.Read(2, messages.MsgFileUpload, messages.MsgTypeStatusFlag)
	if err != nil {
		return nil, fmt.Errorf("cannot read message: %w", err)
	}
	var answer *messages.FileUploadMsg
	switch m := msg.(type) {
	case *messages.FileUploadMsg:
		answer = m
		if !answer.Accepted {
			return nil, fmt.Errorf("file rejected")
		}
	default:
		return nil, fmt.Errorf("wrong answer payload")
	}

	buf := make([]byte, flowDownloadFilesBufferBytes)
	readBytes := answer.FileSize - offset
	totalRead := int64(0)
	for readBytes > 0 {
		(*cw.Conn).SetReadDeadline(time.Now().Add(1 * time.Second))
		count, err := (*cw.Conn).Read(buf)
		if err != nil {
			return nil, fmt.Errorf("cannot read bytes portion: %w", err)
		}

		if count == 0 {
			break
		}

		_, err = f.Write(buf[:count])
		if err != nil {
			return nil, fmt.Errorf("cannot write bytes portion: %w", err)
		}

		readBytes -= int64(count)
		totalRead += int64(count)
	}

	f.Close()
	err = bm.finalizeOutputFile(*filePath)
	if err != nil {
		return nil, fmt.Errorf("cannot finalize output file: %w", err)
	}

	return &common_dto.UnifiedFileInfo{
		UnifiedFile: common_dto.UnifiedFile{
			Type:  file.Type,
			Value: file.Value,
		},
		Size: totalRead,
	}, nil
}

func (bm *BeeManager) getOutputFilePath(file common_dto.UnifiedFile, profile *messages.DeviceBackupSettingsMsg) *string {
	if file.Type != "path" {
		return nil
	}

	if !strings.HasPrefix(file.Value, "/") {
		return nil
	}

	path := strings.Trim(file.Value, "/")
	parts := strings.Split(path, "/")
	if len(parts) < 3 {
		return nil
	}

	for _, part := range parts {
		if part == "." || part == ".." {
			return nil
		}
	}

	var rule *common_dto.BackupSettingsRule
	for _, bind := range profile.BackupPaths {
		if bind.Dir == parts[1] {
			rule = &bind
			break
		}
	}
	if rule == nil {
		return utils.Ptr(filepath.Join(bm.config.DownloadsPath, strings.Join(parts[2:], "/")))
	}

	ruleBase := rule.GetAbsolutePath()
	if ruleBase == nil {
		return nil
	}

	return utils.Ptr(filepath.Join(*ruleBase, strings.Join(parts[2:], "/")))
}

func (bm *BeeManager) prepareOutputFile(filePath string) (f *os.File, offset int64, err error) {
	tempFilePath := filePath + ".btat"
	fileInfo, err := os.Stat(tempFilePath)

	dir := filepath.Dir(filePath)
	if err := os.MkdirAll(dir, 0755); err != nil {
		return nil, 0, fmt.Errorf("cannot create dirs for temp file: %w", err)
	}

	if err == nil {
		file, err := os.OpenFile(tempFilePath, os.O_RDWR|os.O_APPEND|os.O_CREATE, 0644)
		if err != nil {
			return nil, 0, fmt.Errorf("cannot open temp file for append: %w", err)
		}

		return file, fileInfo.Size(), nil
	} else if errors.Is(err, os.ErrNotExist) {
		file, err := os.Create(tempFilePath)
		if err != nil {
			return nil, 0, fmt.Errorf("cannot open new file: %w", err)
		}

		return file, 0, nil
	}

	return nil, 0, fmt.Errorf("cannot open file: %w", err)
}

func (bm *BeeManager) finalizeOutputFile(filePath string) error {
	return os.Rename(filePath+".btat", filePath)
}
