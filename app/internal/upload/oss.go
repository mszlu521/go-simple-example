package upload

import (
	"github.com/mszlu521/thunder/config"
	"github.com/mszlu521/thunder/upload"
)

// Client 全局OSS客户端
var Client *upload.AliyunOSSUpload

func Init(aliyunConf *config.Aliyun) {
	var err error
	Client, err = upload.InitAliyunOSSUpload(
		aliyunConf.GetAccessKeyID(),
		aliyunConf.GetAccessKeySecret(),
		aliyunConf.GetEndpoint(),
		aliyunConf.GetBucket(),
	)
	if err != nil {
		panic(err)
	}
}
