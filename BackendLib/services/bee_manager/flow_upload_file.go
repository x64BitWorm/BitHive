package bee_manager

import (
	"context"
	"errors"
	"fmt"
	"io"
	"log"
	"os"
	"sync"
	"time"
	"unilib/models/bridge"
	"unilib/models/common_dto"
	"unilib/models/messages"
	"unilib/network"
	"unilib/services/encryption"

	"golang.org/x/sync/errgroup"
)

const (
	flowUploadFilesConcurrency = 3
)

func (bm *BeeManager) FlowUploadFiles(ctx context.Context, files []common_dto.UnifiedFile, onMessage func(message bridge.SyncStatusMessage)) ([]common_dto.UnifiedFileInfo, error) {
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
	var uploadedSize int64 = 0
	var resultMtx sync.Mutex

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
					newCw, err := bm.createAuthClient("UploadFile")
					if err != nil {
						return fmt.Errorf("cannot init client: %w", err)
					}
					cw = newCw
				}

				task, ok := <-taskChan
				if !ok {
					break
				}

				uploadedFile, err := bm.flowUploadFile(ctx, cw, task)
				if err != nil {
					log.Printf("[BEE][UPLOAD_FILE] error during upload - %s, file %s\n", err.Error(), task.Value)
					cw.Close()
					cw = nil
					continue
				}

				resultMtx.Lock()
				result = append(result, *uploadedFile)
				uploadedSize += uploadedFile.Size
				if onMessage != nil {
					onMessage(bridge.SyncStatusMessage{
						Files:      len(result),
						FilesTotal: len(files),
						Size:       uploadedSize,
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

func (bm *BeeManager) flowUploadFile(ctx context.Context, cw *network.ConnWrapper, file common_dto.UnifiedFile) (*common_dto.UnifiedFileInfo, error) {
	filePath := file.GetAbsolutePath()
	if filePath == nil {
		return nil, fmt.Errorf("cannot get file info: unknown file type")
	}
	fileInfo, err := os.Stat(*filePath)
	if err != nil {
		return nil, fmt.Errorf("cannot get file info: %w", err)
	}

	fileSize := fileInfo.Size()
	err = cw.Write(2, &messages.FileUploadMsg{
		FileType:    file.Type,
		FileValue:   file.Value,
		IsEncrypted: bm.encryptor.IsEncryptionEnabled(),
		FileSize:    bm.encryptor.GetNewFileSize(fileSize),
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send file info: %w", err)
	}

	msg, err := cw.Read(2, messages.MsgFileUpload)
	if err != nil {
		return nil, fmt.Errorf("cannot read message: %w", err)
	}
	var answer *messages.FileUploadMsg
	switch m := msg.(type) {
	case *messages.FileUploadMsg:
		answer = m
	default:
		return nil, fmt.Errorf("wrong answer payload")
	}

	if !answer.Accepted {
		return nil, fmt.Errorf("hive rejected file")
	}

	buf := make([]byte, 128*1024)
	f, err := os.Open(*filePath)
	if err != nil {
		return nil, fmt.Errorf("cannot open file: %w", err)
	}

	fInOffset := int64(0)
	fOutOffset := int64(0)
	if bm.encryptor.IsEncryptionEnabled() {
		fInOffset, fOutOffset = encryption.GetOffsetFromEncryptedFile(answer.Offset)
	} else {
		_, fInOffset = encryption.GetOffsetFromPlainFile(answer.Offset)
		fOutOffset = 0
	}

	_, err = f.Seek(fInOffset, io.SeekStart)
	if err != nil {
		return nil, fmt.Errorf("cannot seek file contents: %w", err)
	}

	ef, err := bm.encryptor.CreateEncryptorFile(f, encryption.ParseHeader(answer.Header), fOutOffset)
	if err != nil {
		return nil, fmt.Errorf("cannot use encryptor: %w", err)
	}
	defer ef.Close()

	for {
		select {
		case <-ctx.Done():
			return nil, ctx.Err()
		default:
		}

		count, err := ef.Read(buf)
		if err != nil {
			if errors.Is(err, io.EOF) {
				break
			}
			return nil, fmt.Errorf("cannot read bytes portion: %w", err)
		}
		if count == 0 {
			break
		}

		(*cw.Conn).SetWriteDeadline(time.Now().Add(1 * time.Second))
		_, err = (*cw.Conn).Write(buf[:count])
		if err != nil {
			return nil, fmt.Errorf("cannot write bytes portion: %w", err)
		}
	}

	return &common_dto.UnifiedFileInfo{
		Size:        fileSize,
		UnifiedFile: file,
	}, nil
}
