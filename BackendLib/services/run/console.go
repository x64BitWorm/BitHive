package run

// cls; go run cmd/nativelib/main.go --mode server

import (
	"bufio"
	"context"
	"errors"
	"flag"
	"fmt"
	"io"
	"log"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"
	"unilib/models"
	"unilib/models/common_dto"
	"unilib/models/messages"
	"unilib/network"
	"unilib/services"
	"unilib/services/bee_manager"
	"unilib/services/encryption"
	"unilib/services/hive_manager"
	"unilib/utils"
)

var scanner = bufio.NewScanner(os.Stdin)
var synctreeCancel context.CancelFunc

type memoryStorage struct{}

func (memoryStorage) ListKeys() map[string]common_dto.EncryptionKeyPair {
	return map[string]common_dto.EncryptionKeyPair{
		"bbff2233": common_dto.EncryptionKeyPair{
			Id:        "bbff2233",
			Value:     []byte{0xc5, 85, 0x4e, 0x96, 0xc9, 0xe9, 0x04, 0xb6, 0x33, 0x14, 0x02, 0xc6, 0x1a, 0xe5, 0x1d, 0xfe, 0x6a, 0xc9, 0x59, 0xd3, 0x7d, 0xd0, 0xb5, 0xd7, 0xe8, 0xa5, 0x80, 0x81, 0x8d, 0x54, 0x41, 0x00},
			CreatedAt: time.Date(2026, 1, 1, 0, 0, 0, 0, nil),
		},
	}
}

func ConsoleWrapper() {
	log.SetOutput(os.Stdout)
	println("started")
	defer println("finished")

	modePtr := flag.String("mode", "", "client/server")
	flag.Parse()

	wdPath, err := os.Getwd()
	if err != nil {
		panic("cannot get working dir")
	}

	switch *modePtr {
	case "server":
		hive, err := hive_manager.NewHiveManager(&models.HiveConfig[hive_manager.ProcessorContext]{
			// TEST filepath.Join(wdPath, "testing", "server"),
			WorkingPath: "C:\\Users\\Eax\\AppData\\Roaming\\com._64bitworm.bithive\\BitHive",
			// TEST F:\\Projects\\Repos\\BitHive\\BackendLib\\testing\\server-content
			ContentPath:       "C:\\BitHive",
			BackupContentPath: "C:\\BitHiveBackup",
			InstantPath:       "C:\\BitHiveDownloads",
			ListenInterface:   "127.0.0.1",
			ListenPort:        13817,
			Processors: []network.Processor[hive_manager.ProcessorContext]{
				&hive_manager.Signup{},
				&hive_manager.GetBackupProfile{},
				&hive_manager.Signal{},
				&hive_manager.Ping{},
				&hive_manager.GetDiffTree{},
				&hive_manager.UploadFile{},
				&hive_manager.ListTree{},
				&hive_manager.DownloadFile{},
				&hive_manager.GetThumbnails{},
			},
		})
		if err != nil {
			panic("server crashed: " + err.Error())
		}
		signMgr := services.NewSignupManager(hiveSignupManagerCallback)
		hive.RegisterSignupCallback(signMgr.NewRequest, time.Now().Add(time.Minute))
		hive.StartServer()
		for {
			fmt.Print("> ")
			if scanner.Scan() {
				lines := strings.Split(scanner.Text(), " ")
				switch lines[0] {
				case "list":
					devices := hive.Db.ListDevices()
					for _, dev := range devices {
						println(fmt.Sprintf("%d %s", dev.ID, dev.Name))
					}
				case "sign-answer":
					signMgr.ProcessRequest(lines[1] == "true")
				case "gbs":
					id, err := strconv.Atoi(lines[1])
					if err != nil {
						println(err.Error())
					}
					settings, err := hive.Db.GetDeviceBackupSettings(id)
					if err != nil {
						println(err.Error())
					}
					if settings != nil {
						println(settings.RootFolder, settings.BackupPeriod)
					}
				case "sbs":
					id, err := strconv.Atoi(lines[1])
					if err != nil {
						println(err.Error())
					}
					err = hive.Db.SaveDeviceBackupSettings(id, &common_dto.DeviceBackupSettings{
						RootFolder:   lines[2],
						BackupPeriod: 7 * 24 * time.Hour,
						BackupPaths:  make([]common_dto.BackupSettingsRule, 0),
					})
					if err != nil {
						println(err.Error())
					}
				case "connected":
					devs := hive.ListDevicesForSignal()
					for _, devId := range devs {
						println(devId)
					}
				case "signal":
					id, err := strconv.Atoi(lines[1])
					if err != nil {
						println(err.Error())
						continue
					}
					err = hive.SendSignal(id, messages.Signal{
						Type: messages.SignalTypeCheckTree,
						Args: []string{"Test"},
					})
					if err != nil {
						println(err.Error())
					}
				case "stop":
					hive.StopServer()
				default:
					println("unsupported command")
				}
			}
		}

	case "client":
		bee, err := bee_manager.NewBeeManager(&models.BeeConfig{
			WorkingPath:    filepath.Join(wdPath, "testing", "client"),
			DownloadsPath:  "C:\\BitHiveDownloads",
			EncryptWithKey: "bbff2233",
			Port:           13817,
		})
		if err != nil {
			panic("client crashed: " + err.Error())
		}
		if !bee.DetectHostAddress(nil) {
			panic("hive could not be found")
		}
		bee.RegisterSignupCallback(beeSignupCallback)
		if bee.IsHiveAdded() {
			bee.RegisterSignalCallback(beeSignalCallback)
		}

		for {
			fmt.Print("> ")
			if scanner.Scan() {
				lines := strings.Split(scanner.Text(), " ")
				switch lines[0] {
				case "check":
					println(bee.IsHiveAdded())
				case "signup":
					err = bee.FlowSignup()
					if err != nil {
						println("ERR:", err.Error())
					}
					time.Sleep(10 * time.Second)
				case "gbp":
					profile, err := bee.FlowGetBackupProfile(true)
					if err != nil {
						println("ERR:", err.Error())
					}
					for _, rule := range profile.BackupPaths {
						println(fmt.Sprintf("%s: %s, %s", rule.Dir, rule.Type, rule.Value))
					}
				case "stop":
					bee.Stop()
				case "difftree":
					profile, err := bee.FlowGetBackupProfile(true)
					if err != nil {
						println("ERR:", err.Error())
						continue
					}
					syncBack := len(lines) > 1 && lines[1] == "back"
					var params common_dto.DiffTreeParams
					if syncBack {
						params = common_dto.DiffTreeParams{
							FromHiveToBee:          true,
							HiveFilesNewerThanDays: utils.Ptr(90),
						}
					}
					outboxFiles, err := bee.FlowGetGetDiffTree(&profile.DeviceBackupSettings, params)
					if err != nil {
						println("ERR:", err.Error())
						continue
					}
					for _, file := range outboxFiles.Files {
						println(file.Type, ": ", file.Value)
					}
				case "synctree":
					profile, err := bee.FlowGetBackupProfile(true)
					if err != nil {
						println("ERR:", err.Error())
						continue
					}
					outboxFiles, err := bee.FlowGetGetDiffTree(&profile.DeviceBackupSettings, common_dto.DiffTreeParams{})
					if err != nil {
						println("ERR:", err.Error())
						continue
					}
					var ctx context.Context
					ctx, synctreeCancel = context.WithDeadline(context.Background(), time.Now().Add(10*time.Second))
					go func() {
						uploadedFiles, err := bee.FlowUploadFiles(ctx, outboxFiles.Files, nil)
						if err != nil {
							println("ERR:", err.Error())
							return
						}
						for _, file := range uploadedFiles {
							println(file.Type, ": ", file.Value, ' ', file.Size)
						}
						synctreeCancel()
					}()
				case "syncback":
					profile, err := bee.FlowGetBackupProfile(true)
					if err != nil {
						println("ERR:", err.Error())
						continue
					}
					inboxFilesRaw, err := bee.FlowGetGetDiffTree(&profile.DeviceBackupSettings, common_dto.DiffTreeParams{
						FromHiveToBee:          true,
						HiveFilesNewerThanDays: utils.Ptr(90),
					})
					if err != nil {
						println("ERR:", err.Error())
						continue
					}
					inboxFiles := &common_dto.OutboxFiles{
						Files: make([]common_dto.UnifiedFile, 0),
					}
					for _, file := range inboxFilesRaw.Files {
						p := profile.DeviceBackupSettings.ToDownloadPath(file.Type, file.Value)
						if p == nil {
							continue
						}
						inboxFiles.Files = append(inboxFiles.Files, common_dto.UnifiedFile{
							Type:  "path",
							Value: *p,
						})
					}
					var ctx context.Context
					ctx, synctreeCancel = context.WithDeadline(context.Background(), time.Now().Add(10*time.Second))
					go func() {
						downloadedFiles, err := bee.FlowDownloadFiles(ctx, inboxFiles.Files, nil)
						if err != nil {
							println("ERR:", err.Error())
							return
						}
						for _, file := range downloadedFiles {
							println(file.Type, ": ", file.Value, ' ', file.Size)
						}
						synctreeCancel()
					}()
				case "synctree-cancel":
					synctreeCancel()
				case "list":
					path := lines[1]
					entries, err := bee.FlowListTree(&common_dto.ListTreeRequest{
						Path: path,
					})
					if err != nil {
						println("ERR:", err.Error())
						return
					}
					for _, file := range entries.Entries {
						println(file.Name, file.Size, file.IsDir, file.CreatedAt.String())
					}
				case "download":
					var ctx context.Context
					ctx, synctreeCancel = context.WithDeadline(context.Background(), time.Now().Add(10*time.Second))
					files, err := bee.FlowDownloadFiles(ctx, []common_dto.UnifiedFile{
						{
							Type:  "path",
							Value: lines[1],
						},
					}, nil)
					if err != nil {
						println("ERR:", err.Error())
						return
					}
					for _, file := range files {
						println(file.Type, file.Value, file.Size)
					}
				case "beepath":
					profile, err := bee.FlowGetBackupProfile(true)
					if err != nil {
						println("ERR:", err.Error())
						continue
					}
					path := bee.GetOutputFilePath(common_dto.UnifiedFile{
						Type:  "path",
						Value: lines[1],
					}, profile)

					if path != nil {
						println(*path)
					} else {
						println("nil")
					}
				case "thumb":
					thumbs, err := bee.FlowGetThumbnails(lines[1], []string{lines[2]})
					if err != nil {
						println("ERR:", err.Error())
						return
					}
					for k, v := range thumbs {
						filePath := filepath.Join("C:\\BitHiveDownloads\\Thumbs\\", k)
						err := os.WriteFile(filePath, v, 0644)
						if err != nil {
							log.Fatal(err)
						}
					}
				default:
					println("unsupported command")
				}
			}
		}

	case "offline":
		for {
			fmt.Print("> ")
			if scanner.Scan() {
				lines := strings.Split(scanner.Text(), " ")
				switch lines[0] {
				case "encrypt":
					inputFilePath := lines[2]
					outputFilePath := lines[3]

					stg := memoryStorage{}
					encrMgr := encryption.NewEncryptManager(lines[1], stg)
					if encrMgr == nil {
						panic("EncryptManager is nil")
					}

					outExists, head, outSize := utils.GetFileHeader(outputFilePath, encryption.CRYPT_HEADER_SIZE)
					permissions := os.O_RDWR | os.O_CREATE
					fOut, err := os.OpenFile(outputFilePath, permissions, 0644)
					fOutOffset := int64(0)
					if err != nil {
						panic("Open: " + err.Error())
					}

					fIn, err := os.Open(inputFilePath)
					fInOffset := int64(0)
					if outExists {
						fInOffset, fOutOffset = encryption.GetOffsetFromEncryptedFile(outSize)
						println("append", fOutOffset, fInOffset)
						fIn.Seek(fInOffset, io.SeekStart)
						fOut.Seek(fOutOffset, io.SeekStart)
					}
					ef, err := encrMgr.CreateEncryptorFile(fIn, encryption.ParseHeader([17]byte(head)), fOutOffset)
					if err != nil {
						panic("CreateEncryptorFile: " + err.Error())
					}

					buf := make([]byte, 128*1024)
					for {
						count, err1 := ef.Read(buf)
						time.Sleep(20 * time.Millisecond)
						_, err = fOut.Write(buf[:count])
						if err != nil {
							panic(fmt.Errorf("cannot write bytes portion: %w", err).Error())
						}
						if err1 != nil {
							if errors.Is(err1, io.EOF) {
								break
							}
							panic(fmt.Errorf("cannot read bytes portion: %v", err1).Error())
						}
					}
					err = ef.Close()
					if err != nil {
						panic(fmt.Errorf("cannot close: %w", err).Error())
					}
					fOut.Close()
				case "decrypt":
					inputFilePath := lines[2]
					outputFilePath := lines[3]

					stg := memoryStorage{}
					encrMgr := encryption.NewEncryptManager(lines[1], stg)
					if encrMgr == nil {
						panic("EncryptManager is nil")
					}

					fIn, _ := os.Open(inputFilePath)
					fInOffset := int64(0)
					fHeader := make([]byte, 17)
					_, err = io.ReadFull(fIn, fHeader)
					if err != nil {
						panic("ReadFull: " + err.Error())
					}
					fIn.Seek(0, io.SeekStart)

					outExists, _, outSize := utils.GetFileHeader(outputFilePath, encryption.CRYPT_HEADER_SIZE)
					fOut, err := os.OpenFile(outputFilePath, os.O_RDWR|os.O_CREATE, 0644)
					fOutOffset := int64(0)
					if err != nil {
						panic("Open: " + err.Error())
					}
					if outExists {
						fInOffset, fOutOffset = encryption.GetOffsetFromPlainFile(outSize)
						println("append", fOutOffset, fInOffset)
						fIn.Seek(fInOffset, io.SeekStart)
						fOut.Seek(fOutOffset, io.SeekStart)
					}

					fInInfo, err := fIn.Stat()
					if err != nil {
						panic("fIn.Stat: " + err.Error())
					}
					ef, err := encrMgr.CreateDecryptorFile(fOut, encryption.ParseHeader([17]byte(fHeader)), fOutOffset, fInInfo.Size())
					if err != nil {
						panic("CreateDecryptorFile: " + err.Error())
					}

					buf := make([]byte, 128*1024)
					for {
						count, err1 := fIn.Read(buf)
						time.Sleep(20 * time.Millisecond)
						_, err = ef.Write(buf[:count])
						if err != nil {
							panic(fmt.Errorf("cannot write bytes portion: %w", err).Error())
						}
						if err1 != nil {
							if errors.Is(err1, io.EOF) {
								break
							}
							panic(fmt.Errorf("cannot read bytes portion: %v", err1).Error())
						}
					}
					err = ef.Close()
					if err != nil {
						panic(fmt.Errorf("cannot close: %w", err).Error())
					}
					fIn.Close()
				default:
					println("unsupported command")
				}
			}
		}
	}
}

func hiveSignupManagerCallback(args []any) {
	token, ok1 := args[0].(string)
	if !ok1 {
		return
	}

	println("[HIVE] Signup request -", token, "('sign-answer true' for approve)")
}

func beeSignupCallback(args []any) bool {
	token, ok1 := args[0].(string)

	if !ok1 {
		return false
	}

	println("[BEE] signup verify -", token, "['true' for approve]")
	return scanner.Scan() && scanner.Text() == "true"
}

func beeSignalCallback(signal messages.Signal) {
	println("[SIGNAL]", signal.Type, strings.Join(signal.Args, ", "))
}
