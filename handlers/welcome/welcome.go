package welcome

import (
	laravel "go.laravel.com"
	"go.laravel.com/auth"
	"go.laravel.com/web"
)

type Page struct {
	LaravelVersion string
	Authenticated  bool
}

func Show(r *web.Request) *web.Response {
	return web.View("welcome", Page{
		LaravelVersion: laravel.Version,
		Authenticated:  auth.Check(r),
	})
}
