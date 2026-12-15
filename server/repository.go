package server

import "github.com/pusta/openbooks/core"

type Repository struct {
	servers core.IrcServers
}

func NewRepository() *Repository {
	return &Repository{servers: core.IrcServers{}}
}
