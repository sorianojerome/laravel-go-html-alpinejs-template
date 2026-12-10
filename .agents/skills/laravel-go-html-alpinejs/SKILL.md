---
name: laravel-go-html-alpinejs
description: Builds server-rendered Go html/template views with Tailwind CSS and Alpine.js (bundled via Vite) instead of React and Inertia in a Laravel for Go application. Use when creating or editing HTML views under resources/views/, Alpine.js modules under resources/js/alpine/, Vite/Tailwind config, or handlers that render views or respond to Alpine.js fetch requests.
---

# Laravel for Go: HTML Views + Alpine.js

This application intentionally uses **Go `html/template` views + Tailwind CSS + Alpine.js** instead of the default React + Inertia stack. Do not introduce React, `@inertiajs/*`, `inertia.Render`, or `.tsx` files.

## 1. Go Views & Layouts (`resources/views/`)

- Render pages from handlers with `web.View("view.name", data)` using typed structs (never `inertia.Render`).
- View names map to `resources/views/` without `.html`, with dots (`.`) representing subdirectories (e.g. `"auth.login"` → `resources/views/auth/login.html`, `"layouts.app"` → `resources/views/layouts/app.html`).
- Use the appropriate layout for the page:
  - Public / guest pages (Welcome, Login, Register): `{{template "layout" .}}` (`resources/views/layout.html`).
  - Authenticated / admin pages (Dashboard, CRUD pages, interactive workspace): `{{template "layouts.app" .}}` (`resources/views/layouts/app.html`, responsive sidebar layout).
- Keep `@source '../views';` in `resources/css/app.css` so Tailwind CSS v4 scans all `.html` templates.
- Load Vite assets in layouts with `{{vite "resources/css/app.css" "resources/js/app.ts"}}` (omit `viteReactRefresh`).
- Always include `<meta name="csrf-token" content="{{csrfToken}}">` in `<head>` of every layout.

## 2. Backticks for Strings Inside HTML Attributes

In Go's `html/template`, single quotes (`'...'`) are **rune literals**, not strings, and will fail to parse (e.g. `malformed character constant: 'home'`). Nested double quotes (`href="{{route "home"}}"`) are valid Go but break HTML formatters and syntax highlighting in IDEs.

Use **backticks** (Go raw string literals) for template string arguments inside double-quoted HTML attributes:

```html
<a href="{{route `home`}}">Welcome</a>
<form method="POST" action="{{route `logout`}}">
<div x-data="loginForm('{{route `login.store`}}')">
```

Outside HTML attributes (such as top-level `{{template "layouts.app" .}}`, `{{define "head"}}{{head "Dashboard"}}{{end}}`, or `{{with session "status"}}`), regular double quotes are fine.

## 3. Organizing Alpine.js (`resources/js/alpine/*.ts`)

- **Inline `x-data` is only for trivial UI state** (1–2 properties, e.g. `x-data="{ show: true }"` for a dismissible flash alert or `x-data="{ sidebarOpen: false }"` for a drawer toggle).
- **Extract non-trivial Alpine.js logic into `resources/js/alpine/<name>.ts`** whenever a component has form submission, `fetch()` requests, validation error handling, computed helpers, or more than a few lines of state/behavior.
- Register every module in `resources/js/app.ts` with `Alpine.data('<name>', <name>)` before `Alpine.start()`, then reference it cleanly in the HTML view:

```ts
// resources/js/alpine/exampleForm.ts
export function exampleForm(action: string) {
    return {
        // state & methods...
    };
}
```

```ts
// resources/js/app.ts
import Alpine from 'alpinejs';
import { exampleForm } from './alpine/exampleForm';

Alpine.data('exampleForm', exampleForm);
window.Alpine = Alpine;
Alpine.start();
```

```html
<div x-data="exampleForm('{{route `examples.store`}}')">
    <form @submit.prevent="submit" novalidate>...</form>
</div>
```

- When passing structured Go data directly into an Alpine attribute, use Laravel's `json` helper: `<div x-data="{{json .Data}}"></div>` (never use `json` inside a `<script>` tag).

## 4. Submitting Requests from Alpine.js to Laravel for Go

- Read the CSRF token fresh from `<meta name="csrf-token">` on each request (the token rotates on login/logout).
- Send `Content-Type: application/json`, `Accept: application/json`, and `X-CSRF-TOKEN`:

```ts
const token = document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? '';

const response = await fetch(action, {
    method: 'POST',
    headers: {
        'Content-Type': 'application/json',
        Accept: 'application/json',
        'X-CSRF-TOKEN': token,
    },
    body: JSON.stringify(payload),
});
```

- In Go handlers, pass validation/auth errors directly to `web.Fail(err)` — Laravel automatically returns a `422` JSON payload (`{ message, errors: { field: [...] } }`) when `Accept: application/json` is set.
- On success, check `r.ExpectsJSON()` to return JSON (such as `web.JSON(map[string]string{"redirect": redirectURL})` built with `urls.Route(r, "...")`), while still supporting standard redirects for non-JSON requests.

## 5. Verification & Testing

- Test HTML views in `tests/feature/` using `AssertViewIs`, `AssertViewHas`, and `AssertSee` (never `AssertInertia`).
- Test Alpine.js JSON endpoints with `client.PostJSON`, `client.PutJSON`, `client.PatchJSON`, and `client.DeleteJSON`.
- After editing TypeScript/Alpine modules or adding new Tailwind classes in `.html` views, verify with `npm run types:check`, `npm run build`, `go vet ./...`, and `go test ./...`.
