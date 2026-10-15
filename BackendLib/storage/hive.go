package storage

import (
	"database/sql"
	"encoding/json"
	"fmt"
	"sync"
	"time"
	"unilib/models/common_dto"

	_ "github.com/mattn/go-sqlite3"
)

type Device struct {
	ID             int
	Name           string
	Token          string
	BackupSettings *string
	LastUploadedAt *time.Time
	CreatedAt      time.Time
	Permissions    uint
}

type HiveStorage struct {
	DbFile string
	db     *sql.DB
	mu     sync.RWMutex

	tokenToDevice map[string]Device
	idToDevice    map[int]Device
	nameToDevice  map[string]Device
}

func NewHiveStorage(dbFile string) *HiveStorage {
	db, err := sql.Open("sqlite3", dbFile+"?parseTime=true")
	if err != nil {
		panic("Cannot init HiveDb: " + err.Error())
	}

	if err = db.Ping(); err != nil {
		panic("Cannot connect to HiveDb: " + err.Error())
	}

	createTableSQL := `
    CREATE TABLE IF NOT EXISTS devices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT NOT NULL,
        token TEXT NOT NULL UNIQUE,
		backup_settings TEXT,
		last_uploaded_at DATETIME,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
		permissions INTEGER (4) DEFAULT (0) NOT NULL
    );
    
    CREATE INDEX IF NOT EXISTS idx_devices_token ON devices(token);
    `
	_, err = db.Exec(createTableSQL)
	if err != nil {
		panic("Cannot create initial table in HiveDb: " + err.Error())
	}

	result := &HiveStorage{
		DbFile:        dbFile,
		db:            db,
		tokenToDevice: make(map[string]Device),
		idToDevice:    make(map[int]Device),
		nameToDevice:  make(map[string]Device),
	}
	if err = result.loadCacheFromDB(); err != nil {
		panic("Cannot load cache: " + err.Error())
	}

	return result
}

func (hs *HiveStorage) loadCacheFromDB() error {
	hs.mu.Lock()
	defer hs.mu.Unlock()

	query := `SELECT id, name, token, backup_settings, last_uploaded_at, created_at, permissions FROM devices`
	rows, err := hs.db.Query(query)
	if err != nil {
		return err
	}
	defer rows.Close()

	newCache1 := make(map[string]Device)
	newCache2 := make(map[int]Device)
	newCache3 := make(map[string]Device)
	for rows.Next() {
		var dev Device
		err := rows.Scan(&dev.ID, &dev.Name, &dev.Token, &dev.BackupSettings, &dev.LastUploadedAt, &dev.CreatedAt, &dev.Permissions)
		if err != nil {
			return err
		}
		newCache1[dev.Token] = dev
		newCache2[dev.ID] = dev
		newCache3[dev.Name] = dev
	}

	if err = rows.Err(); err != nil {
		return err
	}

	hs.tokenToDevice = newCache1
	hs.idToDevice = newCache2
	hs.nameToDevice = newCache3
	return nil
}

func (hs *HiveStorage) ListDevices() map[int]Device {
	result := make(map[int]Device)
	for _, dev := range hs.idToDevice {
		result[dev.ID] = Device{
			ID:             dev.ID,
			Name:           dev.Name,
			Token:          dev.Token,
			CreatedAt:      dev.CreatedAt,
			LastUploadedAt: dev.LastUploadedAt,
			BackupSettings: dev.BackupSettings,
			Permissions:    dev.Permissions,
		}
	}
	return result
}

func (hs *HiveStorage) GetDeviceBackupSettings(id int) (*common_dto.DeviceBackupSettings, error) {
	if dev, ok := hs.idToDevice[id]; ok {
		var settings common_dto.DeviceBackupSettings
		if dev.BackupSettings == nil {
			return nil, nil
		}

		if err := json.Unmarshal([]byte(*dev.BackupSettings), &settings); err != nil {
			return nil, err
		}
		return &settings, nil
	}

	return nil, fmt.Errorf("device not found")
}

func (hs *HiveStorage) SaveDeviceGeneralSettings(id int, name string, permissions common_dto.DevicePermissions) error {
	if _, ok := hs.idToDevice[id]; ok {
		query := `UPDATE devices SET name = ?, permissions = ? WHERE id = ?`
		_, err := hs.db.Exec(query, name, permissions, id)
		if err != nil {
			return err
		}

		if err = hs.loadCacheFromDB(); err != nil {
			panic("Cannot load cache: " + err.Error())
		}

		return nil
	}

	return fmt.Errorf("device not found")
}

func (hs *HiveStorage) SaveDeviceBackupSettings(id int, settings *common_dto.DeviceBackupSettings) error {
	if _, ok := hs.idToDevice[id]; ok {
		settingsString, err := json.Marshal(*settings)
		if err != nil {
			return err
		}

		query := `UPDATE devices SET backup_settings = ? WHERE id = ?`
		_, err = hs.db.Exec(query, settingsString, id)
		if err != nil {
			return err
		}

		if err = hs.loadCacheFromDB(); err != nil {
			panic("Cannot load cache: " + err.Error())
		}

		return nil
	}

	return fmt.Errorf("device not found")
}

func (hs *HiveStorage) UpdateDeviceLastUploadDate(id int, lastUploadedAt time.Time) error {
	if _, ok := hs.idToDevice[id]; ok {
		query := `UPDATE devices SET last_uploaded_at = ? WHERE id = ?`
		_, err := hs.db.Exec(query, lastUploadedAt, id)
		if err != nil {
			return err
		}

		return nil
	}

	return fmt.Errorf("device not found")
}

func (hs *HiveStorage) GetDeviceId(token string) (int, bool) {
	hs.mu.RLock()
	if device, exists := hs.tokenToDevice[token]; exists {
		hs.mu.RUnlock()
		return device.ID, true
	}
	hs.mu.RUnlock()

	return 0, false
}

func (hs *HiveStorage) FindDevice(id *int, name *string) *Device {
	var dev *Device

	if id != nil {
		found, ok := hs.idToDevice[*id]
		if ok {
			dev = &found
		}
	}

	if name != nil {
		found, ok := hs.nameToDevice[*name]
		if ok {
			if dev != nil && dev.Name != found.Name {
				return nil
			}
			dev = &found
		}
	}

	if dev != nil {
		return &Device{
			ID:             dev.ID,
			Name:           dev.Name,
			Token:          dev.Token,
			CreatedAt:      dev.CreatedAt,
			LastUploadedAt: dev.LastUploadedAt,
			BackupSettings: dev.BackupSettings,
			Permissions:    dev.Permissions,
		}
	}

	return nil
}

func (hs *HiveStorage) AddDevice(token string, name string) (int, error) {
	if id, exists := hs.GetDeviceId(token); exists {
		return id, nil
	}

	query := `INSERT INTO devices (name, token) VALUES (?, ?)`
	result, err := hs.db.Exec(query, name, token)
	if err != nil {
		return 0, err
	}

	id, err := result.LastInsertId()
	if err != nil {
		return 0, err
	}

	if err = hs.loadCacheFromDB(); err != nil {
		panic("Cannot load cache: " + err.Error())
	}

	hs.SaveDeviceBackupSettings(int(id), &common_dto.DeviceBackupSettings{
		RootFolder:   name,
		BackupPeriod: 7 * 24 * time.Hour,
		BackupPaths:  []common_dto.BackupSettingsRule{},
	})

	return int(id), nil
}

func (hs *HiveStorage) DeleteDevice(id int) error {
	query := `DELETE FROM devices WHERE id = ?`
	_, err := hs.db.Exec(query, id)
	if err != nil {
		return err
	}

	if err = hs.loadCacheFromDB(); err != nil {
		panic("Cannot load cache: " + err.Error())
	}

	return nil
}

func (hs *HiveStorage) Close() error {
	if hs.db != nil {
		return hs.db.Close()
	}
	return nil
}
