package feature_test

import (
	"testing"

	"go.laravel.com/hash"
	"go.laravel.com/model"

	"app/database/factories"
	"app/models"
	"app/tests"
)

func TestProfilePageRendersForAuthenticatedUsers(t *testing.T) {
	client := tests.New(t)
	user := client.Create(factories.User, func(u *models.User) {
		u.Name = "Linus Torvalds"
	})

	client.ActingAs(&user).
		Get("/profile").
		AssertOK().
		AssertViewIs("profile.edit").
		AssertSee("Profile Information").
		AssertSee("Linus Torvalds")
}

func TestUsersCanUpdateProfileInformation(t *testing.T) {
	client := tests.New(t)
	user := client.Create(factories.User, func(u *models.User) {
		u.Name = "Old Name"
		u.Email = "old@example.com"
	})

	client.ActingAs(&user).PatchJSON("/profile", map[string]any{
		"name":  "New Name",
		"email": "new@example.com",
	}).AssertOK()

	refreshed, err := model.Find[models.User](client.Context(), user.ID)
	if err != nil {
		t.Fatal(err)
	}
	if refreshed.Name != "New Name" || refreshed.Email != "new@example.com" {
		t.Fatalf("unexpected refreshed user: %+v", refreshed)
	}
}

func TestUsersCanUpdatePassword(t *testing.T) {
	client := tests.New(t)
	user := client.Create(factories.User)

	client.ActingAs(&user).PutJSON("/profile/password", map[string]any{
		"current_password":      "password",
		"password":              "new-password-123",
		"password_confirmation": "new-password-123",
	}).AssertOK()

	refreshed, err := model.Find[models.User](client.Context(), user.ID)
	if err != nil {
		t.Fatal(err)
	}
	if !hash.Check("new-password-123", refreshed.Password) {
		t.Fatalf("expected password hash to match new password")
	}
}

func TestUsersCanDeleteTheirAccount(t *testing.T) {
	client := tests.New(t)
	user := client.Create(factories.User)

	client.ActingAs(&user).DeleteJSON("/profile", map[string]any{
		"password": "password",
	}).AssertOK().AssertJSONStructure([]string{"redirect"}).AssertGuest()

	count, err := model.Query[models.User]().Where("id", "=", user.ID).Count(client.Context())
	if err != nil {
		t.Fatal(err)
	}
	if count != 0 {
		t.Fatalf("expected user to be deleted, found count=%d", count)
	}
}
