package hive_manager

import (
	"bytes"
	"errors"
	"fmt"
	"image"
	"os"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
	"unilib/models/messages"
	"unilib/network"
	"unilib/utils"

	"github.com/disintegration/imaging"
	"github.com/samber/lo"
)

const (
	maxFiles   = 5
	maxImgSide = 7000
)

var supportedExtensions = []string{".jpg", ".jpeg", ".png", ".gif", ".tif", ".tiff", ".bmp"}

type GetThumbnails struct{}

func (p *GetThumbnails) GetInfo() network.ProcessorInfo {
	return network.ProcessorInfo{
		Slug:     "GetThumbnails",
		NeedAuth: true,
		Managed:  false,
	}
}

func (p *GetThumbnails) Process(cw *network.ConnWrapper, prCtx ProcessorContext) (*network.Processor[ProcessorContext], error) {
	if !prCtx.Hive.ratelimit.Allow("GetThumbnails", strconv.Itoa(*prCtx.DeviceId)) {
		return nil, errors.New("ratelimit reached")
	}

	_, err := prCtx.Hive.Db.GetDeviceBackupSettings(*prCtx.DeviceId)
	if err != nil {
		return nil, fmt.Errorf("cannot find backup settings: %w", err)
	}

	msg, err := cw.Read(2, messages.MsgTypeGetThumbnails)
	if err != nil {
		return nil, fmt.Errorf("cannot read get thumbnails message: %w", err)
	}
	var path string
	var files []string
	switch m := msg.(type) {
	case *messages.GetThumbnailsMsg:
		path = m.Path
		if len(m.Files) > maxFiles {
			files = m.Files[:maxFiles]
		} else {
			files = m.Files
		}
		for _, f := range files {
			if !utils.IsValidFileName(f) {
				return nil, fmt.Errorf("wrong input")
			}
		}
	default:
		return nil, fmt.Errorf("wrong answer payload")
	}

	device := prCtx.Hive.Db.FindDevice(prCtx.DeviceId, nil)
	if device == nil {
		return nil, fmt.Errorf("cannot find device")
	}

	result := make(map[string][]byte)
	if folder := prCtx.Hive.HasPathAccess(path, device); folder != nil {
		filePaths := lo.Map(files, func(file string, _ int) string {
			return filepath.Join(*folder, file)
		})

		thumbDb, err := prCtx.Hive.Db.GetThumbnails(filePaths)
		if err != nil {
			return nil, fmt.Errorf("cannot read thumbnails from db: %w", err)
		}

		missingInDb := lo.Filter(filePaths, func(file string, _ int) bool {
			_, ok := thumbDb[file]
			return !ok
		})

		newThumbnails := make(map[string][]byte)
		for _, file := range missingInDb {
			extension := filepath.Ext(strings.ToLower(file))
			if !slices.Contains(supportedExtensions, extension) {
				continue
			}

			if !fitsImageLimits(file) {
				continue
			}

			src, err := imaging.Open(file)
			if err != nil {
				continue
			}

			thumb := imaging.Thumbnail(src, 128, 128, imaging.Box)
			var buf bytes.Buffer
			err = imaging.Encode(&buf, thumb, imaging.JPEG, imaging.JPEGQuality(85))
			if err != nil {
				continue
			}

			newThumbnails[file] = buf.Bytes()
		}

		if len(newThumbnails) > 0 {
			err = prCtx.Hive.Db.AddThumbnails(newThumbnails)
			if err != nil {
				return nil, fmt.Errorf("cannot save thumbnails to db: %w", err)
			}
		}

		result = lo.MapEntries(lo.Assign(thumbDb, newThumbnails), func(key string, value []byte) (string, []byte) {
			return filepath.Base(key), value
		})
	}

	err = cw.Write(2, &messages.GetThumbnailsMsg{
		Path:       path,
		Thumbnails: result,
	})
	if err != nil {
		return nil, fmt.Errorf("cannot send response: %w", err)
	}

	return nil, nil
}

func fitsImageLimits(path string) bool {
	file, err := os.Open(path)
	if err != nil {
		return false
	}
	defer file.Close()

	config, _, err := image.DecodeConfig(file)
	if err != nil {
		return false
	}

	return config.Width <= maxImgSide && config.Height <= maxImgSide
}
