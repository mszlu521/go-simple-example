package inits

import (
	"app/internal/router"

	"github.com/mszlu521/thunder/config"
	"github.com/mszlu521/thunder/database"
	"github.com/mszlu521/thunder/logs"
	"github.com/mszlu521/thunder/server"
	"github.com/mszlu521/thunder/tools/jwt"
)

func Init(s *server.Server, conf *config.Config) {
	database.InitDB(conf.DB.Mysql)
	database.InitRedis(conf.DB.Redis)
	jwt.Init(conf.Jwt.GetSecret())

	// 初始化阿里云OSS
	//aliyunConf := conf.GetAliyun()
	//upload.Init(aliyunConf)

	closeFuncs := s.RegisterRouters(
		&router.Event{},
		&router.ExampleRouter{},
	)
	// 注册事件处理器
	eventRouter := &router.Event{}
	eventRouter.Register()
	logs.Infof("路由初始化完成")
	s.Close = func() {
		for _, f := range closeFuncs {
			err := f()
			if err != nil {
				logs.Error("close func error", "error", err)
				return
			}
		}
	}
}
