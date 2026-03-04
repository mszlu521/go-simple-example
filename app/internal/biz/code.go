package biz

import "github.com/mszlu521/thunder/errs"

var (
	// ErrExample is example error
	ErrExample = errs.NewError(10001, "example error")
)
