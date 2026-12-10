package dashboard

import (
	laravel "go.laravel.com"
	"go.laravel.com/model"
	"go.laravel.com/web"

	"app/models"
)

type Page struct {
	ActiveNav      string
	User           *models.User
	TotalUsers     int
	RecentUsers    []models.User
	LaravelVersion string
}

func Show(r *web.Request) *web.Response {
	totalUsers, err := model.Query[models.User]().Count(r)
	if err != nil {
		return web.Fail(err)
	}

	recentUsers, err := model.Query[models.User]().OrderByDesc("created_at").Limit(5).Get(r)
	if err != nil {
		return web.Fail(err)
	}

	return web.View("dashboard.index", Page{
		ActiveNav:      "dashboard",
		User:           models.CurrentUser(r),
		TotalUsers:     totalUsers,
		RecentUsers:    recentUsers,
		LaravelVersion: laravel.Version,
	})
}
