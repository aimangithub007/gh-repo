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
AUTO_YES=false
COMMIT_MESSAGE="commit otomatis"

show_help() {
cat << EOF

GitHub Repository Creator + Auto Push

USAGE:
  ghrepo .
  ghrepo repo-name

OPTIONS:

  --private
      Create private repository

  --public
      Create public repository (default)

  --desc "text"
      Repository description

  -m "message"
      Commit message

  -y, --yes
      Skip confirmation

  -h, --help
      Show help

EXAMPLES:

  ghrepo .

  ghrepo . --private

  ghrepo pi-gdrive

  ghrepo pi-gdrive --private

  ghrepo . -m "Add upload feature"

  ghrepo . --desc "Google Drive extension"

WORKFLOW:

  New Project:
    git init
    commit
    create github repo
    push

  Existing Repo:
    git add .
    commit
    push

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

    -m)
      COMMIT_MESSAGE="$2"
      shift 2
      ;;

    -y|--yes)
      AUTO_YES=true
      shift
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
echo ""

if ! command -v git >/dev/null 2>&1; then
  echo -e "${RED}Git not found${NC}"
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo -e "${RED}GitHub CLI (gh) not found${NC}"
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo -e "${RED}GitHub authentication not found${NC}"
  echo ""
  echo "Run:"
  echo "gh auth login"
  exit 1
fi

echo -e "${YELLOW}Repository:${NC} $REPO_NAME"
echo -e "${YELLOW}Visibility:${NC} $VISIBILITY"

if [ -n "$DESCRIPTION" ]; then
  echo -e "${YELLOW}Description:${NC} $DESCRIPTION"
fi

if [ "$AUTO_YES" != true ]; then

  echo ""

  read -rp "Continue? [y/N]: " CONFIRM

  case "$CONFIRM" in
    y|Y|yes|YES)
      ;;
    *)
      echo "Cancelled."
      exit 0
      ;;
  esac

fi

#
# Existing repository
#

if git remote get-url origin >/dev/null 2>&1; then

  echo ""
  echo -e "${GREEN}Existing repository detected${NC}"

  git add .

  if ! git diff --cached --quiet; then

      echo ""
      echo -e "${GREEN}Creating commit...${NC}"

      git commit -m "$COMMIT_MESSAGE"

  else

      echo ""
      echo -e "${YELLOW}No changes detected${NC}"

  fi

  echo ""
  echo -e "${GREEN}Pushing changes...${NC}"

  git push

  REMOTE_URL=$(git remote get-url origin)

  echo ""
  echo -e "${GREEN}SUCCESS${NC}"
  echo ""

  echo "Remote:"
  echo "$REMOTE_URL"

  exit 0

fi

#
# New repository
#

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

      echo -e "${RED}No files found${NC}"
      exit 1

  fi

  git commit -m "$COMMIT_MESSAGE"

fi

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

USERNAME=$(gh api user --jq .login)

echo ""
echo -e "${GREEN}SUCCESS${NC}"
echo ""

echo "Repository URL:"
echo "https://github.com/$USERNAME/$REPO_NAME"

echo ""
git status --short