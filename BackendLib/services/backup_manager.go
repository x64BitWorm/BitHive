package services

import (
	"log"
	"os"
	"path/filepath"
	"sync/atomic"
	"time"
	"unilib/models/common_dto"
	"unilib/storage"
	"unilib/utils"
)

type BackupManager struct {
	minutesInterval int
	fromPath        string
	toPath          string
	storage         *storage.HiveStorage
	treeManager     *FileTreeManager
	done            chan struct{}
	ticker          *time.Ticker
	isRunning       atomic.Bool
	newFiles        atomic.Bool
}

func NewBackupManager(minutesInterval int, fromPath, toPath string,
	storage *storage.HiveStorage, treeManager *FileTreeManager) *BackupManager {
	return &BackupManager{
		minutesInterval: minutesInterval,
		fromPath:        fromPath,
		toPath:          toPath,
		storage:         storage,
		treeManager:     treeManager,
	}
}

func (bm *BackupManager) iteration() {
	if !bm.newFiles.CompareAndSwap(true, false) {
		return
	}

	if !utils.IsWritable(bm.toPath) {
		return
	}

	var devicesCount int
	var filesCount int
	var filesDeletedCount int
	log.Printf("[HIVE][BACKUP] started (%v)\n", time.Now())
	for _, device := range bm.storage.ListDevices() {
		if device.Permissions&uint(common_dto.PermBackupContent) == 0 {
			continue
		}
		settings, err := bm.storage.GetDeviceBackupSettings(device.ID)
		if err != nil {
			log.Printf("[HIVE][BACKUP] device settings error - %s\n", err.Error())
			continue
		}

		fromPath := filepath.Join(bm.fromPath, settings.RootFolder)
		toPath := filepath.Join(bm.toPath, settings.RootFolder)

		fromTree, err := bm.treeManager.GetFromPaths([]string{fromPath}, true, nil, false)
		if err != nil {
			log.Printf("[HIVE][BACKUP] from tree error - %s\n", err.Error())
			continue
		}

		toTree, err := bm.treeManager.GetFromPaths([]string{toPath}, true, nil, false)
		if err != nil {
			log.Printf("[HIVE][BACKUP] to tree error - %s\n", err.Error())
			continue
		}

		diff := bm.treeManager.GetIncrementalDiff(toTree, fromTree, int(DiffIncludeNew|DiffReplaceChanged|DiffDeleteMissing))
		devicesCount++
		for fileName, hash := range diff {
			dstFile := filepath.Join(toPath, fileName)
			if hash == -1 {
				if err = os.Remove(dstFile); err != nil {
					log.Printf("[HIVE][BACKUP] file deletion error - %s (%s)\n", err.Error(), fileName)
				}
				filesDeletedCount++
				continue
			}

			if err := os.MkdirAll(filepath.Dir(dstFile), 0755); err != nil {
				log.Printf("[HIVE][BACKUP] create dir error - %s (%s)\n", err.Error(), toPath)
				continue
			}
			err = utils.CopyFile(filepath.Join(fromPath, fileName), dstFile)
			if err != nil {
				log.Printf("[HIVE][BACKUP] file copy error - %s (%s)\n", err.Error(), fileName)
				continue
			}
			filesCount++
		}
	}

	log.Printf("[HIVE][BACKUP] finished (%v)! %d files (and %d deleted), %d devices\n", time.Now(), filesCount, filesDeletedCount, devicesCount)
}

func (bm *BackupManager) NotifyAboutNewFiles() {
	bm.newFiles.Store(true)
}

func (bm *BackupManager) Start() {
	bm.done = make(chan struct{})
	bm.ticker = time.NewTicker(time.Duration(bm.minutesInterval) * time.Minute)
	bm.isRunning.Store(false)
	bm.newFiles.Store(true)
	go func() {
		for {
			select {
			case <-bm.ticker.C:
				if bm.isRunning.CompareAndSwap(false, true) {
					go func() {
						defer func() {
							bm.isRunning.Store(false)
							utils.TryRecover()
						}()
						bm.iteration()
					}()
				}
			case <-bm.done:
				return
			}
		}
	}()
}

func (bm *BackupManager) Stop() {
	if bm.ticker != nil {
		bm.ticker.Stop()
	}
	if bm.done != nil {
		close(bm.done)
	}
}
