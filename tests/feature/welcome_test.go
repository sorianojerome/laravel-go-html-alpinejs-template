package feature_test

import (
	"testing"

	laravel "go.laravel.com"

	"app/tests"
)

func TestTheWelcomePageRenders(t *testing.T) {
	client := tests.New(t)

	client.Get("/").
		AssertOK().
		AssertViewIs("welcome").
		AssertViewHas("LaravelVersion", laravel.Version).
		AssertSee(laravel.Version)
}
