package sync

import (
	"github.com/gin-gonic/gin"
	"github.com/mszlu521/thunder/database"
	"github.com/mszlu521/thunder/req"
	"github.com/mszlu521/thunder/res"
)

type Handler struct {
	service *service
}

func NewHandler() *Handler {
	return &Handler{
		service: newService(database.GetMysqlDB().GormDB),
	}
}

func (h *Handler) Example(c *gin.Context) {
	var exampleReq ExampleReq
	if err := req.JsonParam(c, &exampleReq); err != nil {
		return
	}
	exampleRes, err := h.service.example(exampleReq)
	if err != nil {
		res.Error(c, err)
		return
	}
	res.Success(c, "hello world")
}
