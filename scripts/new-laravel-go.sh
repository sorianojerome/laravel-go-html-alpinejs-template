#!/usr/bin/env bash
set -euo pipefail

TEMPLATE_REPO="sorianojerome/laravel-go-html-alpinejs-template"
USE_GH=false
VISIBILITY="private"
SKIP_UPDATE=false
PROJECT_NAME=""

usage() {
    cat <<EOF
Usage: $(basename "$0") <project-name> [options]

Scaffold a new Laravel for Go (HTML Views + Tailwind CSS + Alpine.js) project.

Options:
  --template <owner/repo>     Template repository (default: ${TEMPLATE_REPO})
  --use-gh                    Create a GitHub repo from the template using gh CLI
  --visibility <private|public>
                              GitHub repo visibility when using --use-gh (default: private)
  --skip-update               Skip updating go.laravel.com to @latest
  -h, --help                  Show this help message
EOF
}

require_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "Error: required command '$1' was not found on PATH." >&2
        exit 1
    fi
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --template)
            TEMPLATE_REPO="${2:?Missing value for --template}"
            shift 2
            ;;
        --use-gh)
            USE_GH=true
            shift
            ;;
        --visibility)
            VISIBILITY="${2:?Missing value for --visibility}"
            if [[ "$VISIBILITY" != "private" && "$VISIBILITY" != "public" ]]; then
                echo "Error: --visibility must be 'private' or 'public'." >&2
                exit 1
            fi
            shift 2
            ;;
        --skip-update)
            SKIP_UPDATE=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            echo "Error: unknown option '$1'" >&2
            usage >&2
            exit 1
            ;;
        *)
            if [[ -z "$PROJECT_NAME" ]]; then
                PROJECT_NAME="$1"
                shift
            else
                echo "Error: unexpected argument '$1'" >&2
                usage >&2
                exit 1
            fi
            ;;
    esac
done

if [[ -z "$PROJECT_NAME" ]]; then
    echo "Error: <project-name> is required." >&2
    usage >&2
    exit 1
fi

require_cmd git
require_cmd go
require_cmd npm
if [[ "$USE_GH" == true ]]; then
    require_cmd gh
fi

if [[ -e "$PROJECT_NAME" ]]; then
    echo "Error: target directory '$PROJECT_NAME' already exists." >&2
    exit 1
fi

# 1. Clone or create from GitHub template
if [[ "$USE_GH" == true ]]; then
    echo ""
    echo "==> Creating GitHub repository '$PROJECT_NAME' from template '$TEMPLATE_REPO'"
    gh repo create "$PROJECT_NAME" --template "$TEMPLATE_REPO" "--${VISIBILITY}" --clone
else
    if [[ "$TEMPLATE_REPO" =~ ^(https?://|git@) ]]; then
        REPO_URL="$TEMPLATE_REPO"
    else
        REPO_URL="https://github.com/${TEMPLATE_REPO}.git"
    fi

    echo ""
    echo "==> Cloning starter template '$TEMPLATE_REPO' into '$PROJECT_NAME'"
    git clone --depth=1 "$REPO_URL" "$PROJECT_NAME"

    rm -rf "${PROJECT_NAME}/.git"
    echo ""
    echo "==> Initializing fresh Git repository"
    (cd "$PROJECT_NAME" && git init)
fi

cd "$PROJECT_NAME"
TARGET_PATH="$(pwd)"

# Remove installer scripts from the scaffolded app if present
rm -f scripts/new-laravel-go.ps1 scripts/new-laravel-go.sh
if [[ -d scripts ]] && [[ -z "$(ls -A scripts)" ]]; then
    rmdir scripts
fi

# 2. Configure .env
echo ""
echo "==> Configuring .env"
if [[ ! -f .env && -f .env.example ]]; then
    cp .env.example .env
fi

if [[ -f .env ]]; then
    if [[ "$PROJECT_NAME" =~ [[:space:]] ]]; then
        APP_NAME_VALUE="\"${PROJECT_NAME}\""
    else
        APP_NAME_VALUE="${PROJECT_NAME}"
    fi
    tmp_env="$(mktemp)"
    awk -v val="$APP_NAME_VALUE" '
        /^APP_NAME=/ { print "APP_NAME=" val; next }
        { print }
    ' .env > "$tmp_env"
    mv "$tmp_env" .env
fi

# 3. Pull the latest official Laravel for Go release
OLD_VERSION="$(go list -m -f '{{.Version}}' go.laravel.com)"
NEW_VERSION="$OLD_VERSION"

if [[ "$SKIP_UPDATE" == false ]]; then
    echo ""
    echo "==> Updating go.laravel.com to latest release"
    go get go.laravel.com@latest
    echo ""
    echo "==> Tidying Go modules"
    go mod tidy
    NEW_VERSION="$(go list -m -f '{{.Version}}' go.laravel.com)"
else
    echo ""
    echo "==> Skipping go.laravel.com update (--skip-update)"
fi

echo ""
echo "==> Generating APP_KEY"
go run . key:generate

# 4. Install frontend dependencies & build assets
echo ""
echo "==> Installing npm dependencies"
npm install

echo ""
echo "==> Building frontend assets"
npm run build

# 5. Verify the fresh project
echo ""
echo "==> Running verification checks (go vet & go test)"
VERIFICATION_FAILED=false
if ! go vet ./... || ! go test ./...; then
    VERIFICATION_FAILED=true
fi

# 6. Summary & upgrade notice
echo ""
echo "============================================================"
echo " Project created: ${TARGET_PATH}"
echo " go.laravel.com : ${NEW_VERSION}"
echo "============================================================"

if [[ "$OLD_VERSION" != "$NEW_VERSION" ]]; then
    DOCS_DIR="$(go list -m -f '{{.Dir}}' go.laravel.com)"
    echo ""
    echo "[UPGRADE NOTICE]"
    echo "go.laravel.com upgraded from ${OLD_VERSION} to ${NEW_VERSION}."
    echo "If any checks failed due to breaking changes, run the 'upgrading-laravel-go' skill"
    echo "or review: ${DOCS_DIR}/docs/upgrade.md"
fi

if [[ "$VERIFICATION_FAILED" == true ]]; then
    echo ""
    echo "Verification checks failed. Please review the errors above." >&2
    exit 1
fi

echo ""
echo "Next steps:"
echo "  cd ${PROJECT_NAME}"
echo "  # Update DATABASE_URL in .env if needed, then run:"
echo "  go run . migrate"
echo "  npm run dev"
