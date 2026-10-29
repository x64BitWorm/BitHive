package run

// cls; go run cmd/nativelib/main.go --mode server

import (
	"bufio"
	"context"
	"flag"
	"fmt"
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
	"unilib/services/hive_manager"
	"unilib/utils"
)

var scanner = bufio.NewScanner(os.Stdin)
var synctreeCancel context.CancelFunc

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
			WorkingPath:   filepath.Join(wdPath, "testing", "client"),
			DownloadsPath: "C:\\BitHiveDownloads",
			Port:          13817,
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
