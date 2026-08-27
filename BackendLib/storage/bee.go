package storage

import (
	"database/sql"
	"sync"

	_ "github.com/mattn/go-sqlite3"
)

type Setting struct {
	ID    int
	Key   string
	Value string
}

type BeeStorage struct {
	DbFile string
	db     *sql.DB
	mu     sync.RWMutex

	settingsPairs map[string]Setting
}

func NewBeeStorage(dbFile string) *BeeStorage {
	db, err := sql.Open("sqlite3", dbFile)
	if err != nil {
		panic("Cannot init BeeDb: " + err.Error())
	}

	if err = db.Ping(); err != nil {
		panic("Cannot connect to BeeDb: " + err.Error())
	}

	createTableSQL := `
    CREATE TABLE IF NOT EXISTS settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key TEXT NOT NULL UNIQUE,
		value TEXT
    );
    
    CREATE INDEX IF NOT EXISTS idx_settings_key ON settings(key);
    `
	_, err = db.Exec(createTableSQL)
	if err != nil {
		panic("Cannot create initial table in BeeDb: " + err.Error())
	}

	result := &BeeStorage{
		DbFile:        dbFile,
		db:            db,
		settingsPairs: make(map[string]Setting),
	}
	if err = result.loadCacheFromDB(); err != nil {
		panic("Cannot load cache: " + err.Error())
	}

	return result
}

func (bs *BeeStorage) loadCacheFromDB() error {
	bs.mu.Lock()
	defer bs.mu.Unlock()

	query := `SELECT id, key, value FROM settings`
	rows, err := bs.db.Query(query)
	if err != nil {
		return err
	}
	defer rows.Close()

	newCache := make(map[string]Setting)
	for rows.Next() {
		var setting Setting
		err := rows.Scan(&setting.ID, &setting.Key, &setting.Value)
		if err != nil {
			return err
		}
		newCache[setting.Key] = setting
	}

	if err = rows.Err(); err != nil {
		return err
	}

	bs.settingsPairs = newCache
	return nil
}

func (bs *BeeStorage) GetSetting(key string) (string, bool) {
	bs.mu.RLock()
	if setting, exists := bs.settingsPairs[key]; exists {
		bs.mu.RUnlock()
		return setting.Value, true
	}
	bs.mu.RUnlock()

	return "", false
}

func (bs *BeeStorage) SetSetting(key string, value string) error {
	bs.mu.Lock()
	defer bs.mu.Unlock()

	query := `INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)`
	_, err := bs.db.Exec(query, key, value)
	if err != nil {
		panic("failed to set setting: " + err.Error())
	}

	bs.settingsPairs[key] = Setting{
		Key:   key,
		Value: value,
	}

	return nil
}

func (bs *BeeStorage) Close() error {
	if bs.db != nil {
		return bs.db.Close()
	}
	return nil
}
