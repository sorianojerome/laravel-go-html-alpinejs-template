# Laravel for Go — HTML Views + Tailwind CSS + Alpine.js Starter Template

A full-stack [Laravel for Go](https://laravel.com/go/docs) (`go.laravel.com`) starter template using server-rendered Go `html/template` views, **Tailwind CSS v4**, and **Alpine.js** (bundled via Vite) instead of React + Inertia.

## What's Included

- **Go `html/template` views** under `resources/views/` (`layout.html`, `welcome.html`).
- **Tailwind CSS v4** configured in `resources/css/app.css` with `@source '../views';`.
- **Alpine.js** bundled via Vite (`resources/js/app.ts`) with modular components under `resources/js/alpine/`.
- **AI Agent Skills** aligned to this stack (`AGENTS.md` and `.agents/skills/laravel-go-html-alpinejs/`).
- **Automated New-Project Installers** (`scripts/new-laravel-go.ps1` and `scripts/new-laravel-go.sh`).

## Creating a New Project

### Windows (PowerShell)

```powershell
# Clone locally and initialize a fresh Git repo:
.\scripts\new-laravel-go.ps1 my-new-app

# Or create a new GitHub repo from this template using GitHub CLI (gh):
.\scripts\new-laravel-go.ps1 my-new-app -UseGh -Visibility private
```

### macOS / Linux / Git Bash

```bash
# Clone locally and initialize a fresh Git repo:
./scripts/new-laravel-go.sh my-new-app

# Or create a new GitHub repo from this template using GitHub CLI (gh):
./scripts/new-laravel-go.sh my-new-app --use-gh --visibility private
```

Each installer script:
1. Clones `sorianojerome/laravel-go-html-alpinejs-template` (or creates a new repo via `gh repo create --template`).
2. Copies `.env.example` to `.env`, sets `APP_NAME`, and generates `APP_KEY` (`go run . key:generate`).
3. Updates `go.laravel.com` to `@latest` and runs `go mod tidy` (printing an upgrade notice if the version changed).
4. Runs `npm install` and `npm run build`.
5. Runs `go vet ./...` and `go test ./...`.

## Local Development

```powershell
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
