# Laravel for Go — HTML Views + Tailwind CSS + Alpine.js Starter Template

A full-stack [Laravel for Go](https://laravel.com/go/docs) (`go.laravel.com`) starter template using server-rendered Go `html/template` views, **Tailwind CSS v4**, and **Alpine.js** (bundled via Vite) instead of React + Inertia.

## What's Included

- **Go `html/template` views** under `resources/views/` (`layout.html`, `welcome.html`).
- **Tailwind CSS v4** configured in `resources/css/app.css` with `@source '../views';`.
- **Alpine.js** bundled via Vite (`resources/js/app.ts`) with modular components under `resources/js/alpine/`.
- **AI Agent Skills** aligned to this stack (`AGENTS.md` and `.agents/skills/laravel-go-html-alpinejs/`).

## Creating a New Project

Use the standalone Go CLI installer ([install-laravel-go-html-alpinejs](https://github.com/sorianojerome/install-laravel-go-html-alpinejs)):

```bash
# Install once globally
go install github.com/sorianojerome/install-laravel-go-html-alpinejs@latest

# Create a new project from anywhere
install-laravel-go-html-alpinejs my-new-app
```

Or run directly without installing:

```bash
go run github.com/sorianojerome/install-laravel-go-html-alpinejs@latest my-new-app
```

## Local Development

```bash
# Start Go server, queue worker, and Vite dev server
npm run dev

# Verification commands
npm run types:check
npm run check
npm run build
go vet ./...
go test ./...
```

## License

Laravel for Go is open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).
