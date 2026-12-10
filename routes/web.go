package routes

import (
	"net/http"

	"go.laravel.com/auth"
	"go.laravel.com/config"
	"go.laravel.com/routing"
	"go.laravel.com/web"

	"app/handlers/dashboard"
	"app/handlers/password"
	"app/handlers/profile"
	"app/handlers/registrations"
	"app/handlers/sessions"
	"app/handlers/welcome"
)

func Web(route *routing.Router, cfg *config.Config) {
	route.Get("/", welcome.Show).Name("home")

	route.Middleware(auth.RedirectIfAuthenticated{}).Group(func(route *routing.Router) {
		route.Get("/login", sessions.Create).Name("login")
		route.Post("/login", sessions.Store).Name("login.store")

		route.Get("/register", registrations.Create).Name("register")
		route.Post("/register", registrations.Store).Name("register.store")
	})

	route.Middleware(auth.Authenticate{}).Group(func(route *routing.Router) {
		route.Post("/logout", sessions.Destroy).Name("logout")

		route.Get("/dashboard", dashboard.Show).Name("dashboard")

		route.Get("/profile", profile.Edit).Name("profile.edit")
		route.Patch("/profile", profile.Update).Name("profile.update")
		route.Delete("/profile", profile.Destroy).Name("profile.destroy")

		route.Put("/profile/password", password.Update).Name("profile.password.update")
	})

	route.Fallback(func(*web.Request) *web.Response {
		return web.Abort(http.StatusNotFound)
	})
}
