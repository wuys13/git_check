#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="git_check"
SKILL_DIR="$HOME/.claude/skills/$SKILL_NAME"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_FILE="$SCRIPT_DIR/skill/SKILL.md"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

usage() {
  echo "Usage: $0 [--uninstall]"
  echo ""
  echo "  (no args)     Install the $SKILL_NAME skill"
  echo "  --uninstall   Remove the $SKILL_NAME skill"
}

install() {
  if [ ! -f "$SOURCE_FILE" ]; then
    echo -e "${RED}Error: skill/SKILL.md not found at $SOURCE_FILE${NC}"
    echo "Please run this script from the git_check project root."
    exit 1
  fi

  mkdir -p "$SKILL_DIR"
  cp "$SOURCE_FILE" "$SKILL_DIR/SKILL.md"

  echo -e "${GREEN}Installed successfully!${NC}"
  echo "  Skill file: $SKILL_DIR/SKILL.md"
  echo ""
  echo "You can now use /git_check in Claude Code."
}

uninstall() {
  if [ -d "$SKILL_DIR" ]; then
    rm -rf "$SKILL_DIR"
    echo -e "${GREEN}Uninstalled successfully!${NC}"
    echo "  Removed: $SKILL_DIR"
  else
    echo -e "${YELLOW}Nothing to uninstall — $SKILL_DIR does not exist.${NC}"
  fi
}

case "${1:-}" in
  --uninstall)
    uninstall
    ;;
  --help|-h)
    usage
    ;;
  "")
    install
    ;;
  *)
    echo -e "${RED}Unknown option: $1${NC}"
    usage
    exit 1
    ;;
esac
