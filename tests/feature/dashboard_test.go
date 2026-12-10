package feature_test

import (
	"testing"

	"app/database/factories"
	"app/models"
	"app/tests"
)

func TestGuestsAreRedirectedFromDashboardToLogin(t *testing.T) {
	client := tests.New(t)

	client.Get("/dashboard").AssertRedirect("/login")
}

func TestAuthenticatedUsersCanViewDashboard(t *testing.T) {
	client := tests.New(t)
	user := client.Create(factories.User, func(u *models.User) {
		u.Name = "Grace Hopper"
	})

	client.ActingAs(&user).
		Get("/dashboard").
		AssertOK().
		AssertViewIs("dashboard.index").
		AssertSee("Grace Hopper").
		AssertViewHas("TotalUsers", 1)
}
