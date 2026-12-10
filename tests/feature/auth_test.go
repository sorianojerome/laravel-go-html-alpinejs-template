package feature_test

import (
	"testing"

	"go.laravel.com/model"

	"app/database/factories"
	"app/models"
	"app/tests"
)

func TestGuestsCanViewLoginAndRegisterPages(t *testing.T) {
	client := tests.New(t)

	client.Get("/login").AssertOK().AssertViewIs("auth.login").AssertSee("Sign in to your account")
	client.Get("/register").AssertOK().AssertViewIs("auth.register").AssertSee("Create your account")
}

func TestUsersCanRegisterAndAreRedirectedToDashboard(t *testing.T) {
	client := tests.New(t)

	client.PostJSON("/register", map[string]any{
		"name":                  "Ada Lovelace",
		"email":                 "Ada@Example.com",
		"password":              "secret123",
		"password_confirmation": "secret123",
	}).AssertOK().AssertJSONStructure([]string{"redirect"}).AssertAuthenticated()

	user, err := model.Query[models.User]().Where("email", "=", "ada@example.com").First(client.Context())
	if err != nil {
		t.Fatalf("expected registered user in database: %v", err)
	}
	if user.Name != "Ada Lovelace" {
		t.Fatalf("user.Name = %q, want %q", user.Name, "Ada Lovelace")
	}
}

func TestUsersCanSignInAndSignOut(t *testing.T) {
	client := tests.New(t)
	user := client.Create(factories.User)

	// Wrong password fails with 422
	client.PostJSON("/login", map[string]any{
		"email":    user.Email,
		"password": "wrong-password",
	}).AssertUnprocessable().AssertGuest()

	// Valid credentials succeed (factory default password is "password")
	client.PostJSON("/login", map[string]any{
		"email":    user.Email,
		"password": "password",
	}).AssertOK().AssertJSONStructure([]string{"redirect"}).AssertAuthenticatedAs(&user)

	// Logout returns to home
	client.Post("/logout", nil).AssertRedirect("/").AssertGuest()
}

func TestAuthenticatedUsersAreRedirectedAwayFromGuestAuthPages(t *testing.T) {
	client := tests.New(t)
	user := client.Create(factories.User)

	client.ActingAs(&user).Get("/login").AssertRedirect("/dashboard")
	client.ActingAs(&user).Get("/register").AssertRedirect("/dashboard")
}
