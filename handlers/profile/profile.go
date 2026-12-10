package profile

import (
	"go.laravel.com/auth"
	"go.laravel.com/model"
	"go.laravel.com/urls"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/models"
)

type EditPage struct {
	ActiveNav string
	User      *models.User
}

type UpdateProfile struct {
	Name  string `json:"name"`
	Email string `json:"email" transform:"lowercase"`
}

type DeleteAccount struct {
	Password string `json:"password"`
}

func (f *DeleteAccount) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Password, rule.Required, auth.CurrentPassword),
	)
}

func Edit(r *web.Request) *web.Response {
	return web.View("profile.edit", EditPage{
		ActiveNav: "profile",
		User:      models.CurrentUser(r),
	})
}

func Update(r *web.Request) *web.Response {
	user := models.CurrentUser(r)

	var form UpdateProfile
	if err := r.ValidateInto(&form,
		rule.Field(&form.Name, rule.Required, rule.Max(255)),
		rule.Field(&form.Email, rule.Required, rule.Email, rule.Max(255), model.Unique[models.User]().Ignore(user)),
	); err != nil {
		return web.Fail(err)
	}

	if form.Email != user.Email {
		user.EmailVerifiedAt = nil
	}
	user.Name = form.Name
	user.Email = form.Email

	if err := model.Save(r, user); err != nil {
		return web.Fail(err)
	}

	if r.ExpectsJSON() {
		return web.JSON(map[string]string{
			"message": "Profile information updated.",
		})
	}

	return web.RedirectRoute("profile.edit").With("status", "Profile information updated.")
}

func Destroy(r *web.Request) *web.Response {
	if _, err := r.Validate[DeleteAccount](); err != nil {
		return web.Fail(err)
	}

	user := models.CurrentUser(r)

	if err := auth.Logout(r); err != nil {
		return web.Fail(err)
	}

	if err := model.Delete(r, user); err != nil {
		return web.Fail(err)
	}

	if r.ExpectsJSON() {
		target, err := urls.Route(r, "home")
		if err != nil {
			return web.Fail(err)
		}

		return web.JSON(map[string]string{"redirect": target})
	}

	return web.RedirectRoute("home")
}
