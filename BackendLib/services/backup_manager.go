package services

import (
	"log"
	"os"
	"path/filepath"
	"strings"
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

func (bm *BackupManager) iteration() bool {
	if bm.isStopped() {
		return false
	}

	started := time.Now()
	var devicesCount int
	var filesCount int
	var hasErrors bool
	log.Printf("[HIVE][BACKUP] started (%v)\n", started)
	defer func() {
		log.Printf("[HIVE][BACKUP] finished (%v)! %d files, %d devices\n",
			time.Since(started).Round(time.Second), filesCount, devicesCount)
	}()

	for _, device := range bm.storage.ListDevices() {
		if bm.isStopped() {
			return false
		}
		if device.Permissions&uint(common_dto.PermBackupContent) == 0 {
			continue
		}
		settings, err := bm.storage.GetDeviceBackupSettings(device.ID)
		if err != nil {
			log.Printf("[HIVE][BACKUP] device settings error - %s\n", err.Error())
			hasErrors = true
			continue
		}

		fromPath := filepath.Join(bm.fromPath, settings.RootFolder)
		toPath := filepath.Join(bm.toPath, settings.RootFolder)

		fromTree, err := bm.treeManager.GetFromPaths([]string{fromPath}, true, nil, false)
		if err != nil {
			log.Printf("[HIVE][BACKUP] from tree error - %s\n", err.Error())
			hasErrors = true
			continue
		}

		toTree, err := bm.treeManager.GetFromPaths([]string{toPath}, true, nil, false)
		if err != nil {
			log.Printf("[HIVE][BACKUP] to tree error - %s\n", err.Error())
			hasErrors = true
			continue
		}

		diff := bm.treeManager.GetIncrementalDiff(toTree, fromTree, int(DiffIncludeNew|DiffReplaceChanged))
		devicesCount++
		for fileName := range diff {
			if bm.isStopped() {
				return false
			}
			if strings.HasSuffix(fileName, ".btat") {
				continue
			}

			dstFile := filepath.Join(toPath, fileName)
			if err := os.MkdirAll(filepath.Dir(dstFile), 0755); err != nil {
				log.Printf("[HIVE][BACKUP] create dir error - %s (%s)\n", err.Error(), toPath)
				hasErrors = true
				continue
			}
			if err := utils.CopyFile(filepath.Join(fromPath, fileName), dstFile); err != nil {
				log.Printf("[HIVE][BACKUP] file copy error - %s (%s)\n", err.Error(), fileName)
				hasErrors = true
				continue
			}
			filesCount++
		}
	}

	if hasErrors {
		bm.newFiles.Store(true)
	}
	return true
}

func (bm *BackupManager) isStopped() bool {
	select {
	case <-bm.done:
		return true
	default:
		return false
	}
}

func (bm *BackupManager) runIteration() {
	if bm.isStopped() || !bm.isRunning.CompareAndSwap(false, true) {
		return
	}

	go func() {
		defer func() {
			bm.isRunning.Store(false)
			utils.TryRecover()
		}()
		if !utils.IsWritable(bm.toPath) {
			return
		}
		if !bm.newFiles.CompareAndSwap(true, false) {
			return
		}
		bm.iteration()
	}()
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
				bm.runIteration()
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
