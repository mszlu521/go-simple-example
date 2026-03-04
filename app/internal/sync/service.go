package sync

import (
	"app/internal/biz"

	"github.com/mszlu521/thunder/logs"
	"gorm.io/gorm"
)

type service struct {
	repo repository
}

func (s *service) example(req ExampleReq) (*ExampleRes, error) {
	err := s.repo.createExample(&Example{
		NickName: req.NickName,
	})
	if err != nil {
		logs.Errorf("create example error: %v", err)
		return nil, biz.ErrExample
	}
	return &ExampleRes{
		Token: "example",
	}, nil
}

func newService(db *gorm.DB) *service {
	return &service{
		repo: newModels(db),
	}
}
