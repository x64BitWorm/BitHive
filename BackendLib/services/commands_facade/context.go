package commands_facade

import (
	bee_manager_models "unilib/models/bee_manager"
	"unilib/services"
	"unilib/services/bee_manager"
	"unilib/services/hive_manager"
)

var (
	hive      *hive_manager.HiveManager
	bee       *bee_manager.BeeManager
	signupMgr *services.SignupManager

	syncState *bee_manager_models.SyncProcessingState
)
