#!/usr/bin/env bash

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

VISIBILITY="public"
DESCRIPTION=""
REPO_NAME=""

show_help() {
cat << EOF

GitHub Repository Creator

USAGE:
  ghrepo [repo-name] [options]

OPTIONS:
  --private           Create private repository
  --public            Create public repository (default)
  --desc "text"       Repository description
  -h, --help          Show this help

EXAMPLES:

  ghrepo
      Create public repo using current folder name

  ghrepo my-project
      Create public repo named my-project

  ghrepo my-project --private
      Create private repo

  ghrepo --private
      Create private repo using current folder name

  ghrepo my-project --desc "My awesome project"
      Create public repo with description

WORKFLOW:

  1. Initialize git (if needed)
  2. Create initial commit (if needed)
  3. Create GitHub repository
  4. Add remote origin
  5. Push main branch

REQUIREMENTS:

  - git installed
  - gh (GitHub CLI) installed
  - gh auth login completed

EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --private)
      VISIBILITY="private"
      shift
      ;;
    --public)
      VISIBILITY="public"
      shift
      ;;
    --desc)
      DESCRIPTION="$2"
      shift 2
      ;;
    -h|--help)
      show_help
      exit 0
      ;;
    *)
      REPO_NAME="$1"
      shift
      ;;
  esac
done

if [ -z "$REPO_NAME" ]; then
  show_help
  exit 0
fi

if [ "$REPO_NAME" = "." ]; then
  REPO_NAME=$(basename "$PWD")
fi

echo -e "${BLUE}GitHub Repo Creator${NC}"

if ! command -v git >/dev/null 2>&1; then
  echo -e "${RED}Git tidak ditemukan${NC}"
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo -e "${RED}GitHub CLI (gh) tidak ditemukan${NC}"
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo -e "${RED}Belum login GitHub${NC}"
  echo ""
  echo "Jalankan:"
  echo "gh auth login"
  exit 1
fi

if [ -z "$REPO_NAME" ]; then
  REPO_NAME=$(basename "$PWD")
fi

echo ""
echo -e "${YELLOW}Repository:${NC} $REPO_NAME"
echo -e "${YELLOW}Visibility:${NC} $VISIBILITY"

if [ ! -d ".git" ]; then
  echo ""
  echo -e "${GREEN}Initializing git...${NC}"
  git init
fi

git branch -M main >/dev/null 2>&1 || true

if ! git rev-parse HEAD >/dev/null 2>&1; then

  echo ""
  echo -e "${GREEN}Creating initial commit...${NC}"

  git add .

  if git diff --cached --quiet; then
    echo -e "${RED}Tidak ada file untuk di-commit${NC}"
    exit 1
  fi

  git commit -m "Initial commit"
fi

if git remote get-url origin >/dev/null 2>&1; then

  echo ""
  echo -e "${YELLOW}Remote origin sudah ada:${NC}"
  git remote get-url origin

else

  echo ""
  echo -e "${GREEN}Creating GitHub repository...${NC}"

  ARGS=(
    "$REPO_NAME"
    "--$VISIBILITY"
    "--source=."
    "--remote=origin"
    "--push"
  )

  if [ -n "$DESCRIPTION" ]; then
    ARGS+=("--description" "$DESCRIPTION")
  fi

  gh repo create "${ARGS[@]}"
fi

USERNAME=$(gh api user --jq .login)

echo ""
echo -e "${GREEN}SUCCESS${NC}"
echo ""
echo "Repository URL:"
echo "https://github.com/$USERNAME/$REPO_NAME"
echo ""

git status --short