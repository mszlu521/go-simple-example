package sync

type repository interface {
	createExample(example *Example) error
}
