package main

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"net"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"unilib/models"
	"unilib/models/bridge"
	"unilib/services/commands_facade"
	"unilib/utils"

	"gopkg.in/yaml.v3"
)

/*
	hivetool-amd64 --mode daemon --config /etc/hivetool/config.yaml
	hivetool-amd64 status
*/

func daemonEntry(config string) error {
	if err := os.MkdirAll("/run/hivetool", 0750); err != nil {
		return err
	}
	_ = os.Remove("/run/hivetool/control.sock")

	l, err := net.Listen("unix", "/run/hivetool/control.sock")
	if err != nil {
		return fmt.Errorf("cannot listen on UDS: %w", err)
	}

	if err := os.Chmod("/run/hivetool/control.sock", 0600); err != nil {
		l.Close()
		return err
	}

	c, err := readConfig(config)
	if err != nil {
		return fmt.Errorf("config: %w", err)
	}
	cfg = *c

	err = commands_facade.HiveStart(bridge.HiveStartIn{
		WorkingPath:       cfg.WorkingPath,
		ContentPath:       cfg.ContentPath,
		BackupContentPath: cfg.BackupContentPath,
		InstantPath:       cfg.InstantPath,
		UploadBlocked:     cfg.UploadBlocked,
		ListenInterface:   cfg.ListenInterface,
		ListenPort:        cfg.ListenPort,
		DisableUdpBeacon:  cfg.DisableUdpBeacon,
	})
	if err != nil {
		return fmt.Errorf("cannot start hive: %w", err)
	}

	mux := http.NewServeMux()
	mux.HandleFunc("POST /execute", func(w http.ResponseWriter, r *http.Request) {
		defer utils.TryRecover()

		r.Body = http.MaxBytesReader(w, r.Body, 1<<20)

		var req bridge.CommandIn
		dec := json.NewDecoder(r.Body)
		dec.DisallowUnknownFields()
		if err := dec.Decode(&req); err != nil {
			return
		}

		w.Header().Set("Content-Type", "application/json")
		resp := processCommand(req)
		_ = json.NewEncoder(w).Encode(resp)
	})

	ctx, _ := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	go func() {
		<-ctx.Done()
		processCommand(bridge.CommandIn{Command: "stop"})
	}()

	srv = &http.Server{
		Handler: mux,
	}

	return srv.Serve(l)
}

func readConfig(path string) (*models.ToolConfig, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, fmt.Errorf("config reading error: %w", err)
	}

	result := models.ToolConfig{}
	err = yaml.Unmarshal([]byte(data), &result)
	if err != nil {
		return nil, fmt.Errorf("config reading error: %w", err)
	}

	err = result.Validate()
	if err != nil {
		return nil, fmt.Errorf("validation error: %w", err)
	}

	return &result, nil
}

func cliEntry(args []string) error {
	tr := &http.Transport{
		DialContext: func(ctx context.Context, _, _ string) (net.Conn, error) {
			var d net.Dialer
			return d.DialContext(ctx, "unix", "/run/hivetool/control.sock")
		},
	}
	c := &http.Client{Transport: tr, Timeout: 30 * time.Second}

	payload, err := json.Marshal(bridge.CommandIn{
		Command: args[0],
		Args:    args[1:],
	})
	if err != nil {
		return err
	}

	req, err := c.Post("http://x/execute", "application/json", bytes.NewReader(payload))
	if err != nil {
		return fmt.Errorf("cannot get response: %w", err)
	}
	defer req.Body.Close()

	var resp bridge.CommandOut
	dec := json.NewDecoder(req.Body)
	if err := dec.Decode(&resp); err != nil {
		return fmt.Errorf("cannot get response: %w", err)
	}

	if resp.Failed {
		return errors.New(resp.Output)
	}

	fmt.Fprintln(os.Stdout, resp.Output)
	return nil
}

func main() {
	modePtr := flag.String("mode", "cli", "daemon/cli")
	configPtr := flag.String("config", "", "path to config yaml file")
	flag.Parse()

	if modePtr == nil {
		fmt.Fprintln(os.Stderr, errors.New("mode not specified"))
		os.Exit(1)
	}

	var err error
	switch *modePtr {
	case "daemon":
		if configPtr == nil || *configPtr == "" {
			err = errors.New("config path not specified")
			break
		}
		err = daemonEntry(*configPtr)
		if errors.Is(err, http.ErrServerClosed) {
			err = nil // expected on stop command
		}
	case "cli":
		args := flag.Args()
		if len(args) == 0 {
			fmt.Fprintln(os.Stdout, `Usage of BitHive (1.0.1) -
  stop                       - stops hive service
  signup                     - starts signup process for 5 minutes
    signup list              - show current auth device
    signup approve|decline   - answer for device auth
    signup stop              - stops signup process
  signout <device_id>        - kick device from hive
  status                     - show Active/IsWritable hive status
  devices                    - prints all added devices
  device <device_id>         - prints info about specific device
  update <device_id> <name>  - updates device settings
    <permissions>
    <backup_settings>          sample "BackupPaths":[{"Dir":"Photos","Type":"path","Value":"/storage/emulated/0/DCIM"}]
			`)
			break
		}
		err = cliEntry(args)
	default:
		err = errors.New("unknown mode")
	}

	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
