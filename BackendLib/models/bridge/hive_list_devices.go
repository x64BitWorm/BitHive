package bridge

import "unilib/storage"

type HiveListDevicesOut struct {
	Devices []storage.Device `json:"devices"`
}
