package sync

import "gorm.io/gorm"

type Example struct {
	NickName string `gorm:"size:100" json:"nickName"`
}

type models struct {
	db *gorm.DB
}

func newModels(db *gorm.DB) *models {
	return &models{
		db: db,
	}
}
func (m *models) createExample(example *Example) error {
	return m.db.Create(example).Error
}
