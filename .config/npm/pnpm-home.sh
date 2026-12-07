# shellcheck shell=bash
if [[ -z "${PNPM_HOME:-}" ]]; then
  if [[ "$OSTYPE" == darwin* ]]; then
    PNPM_HOME="$HOME/Library/pnpm"
  else
    PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
  fi
fi
export PNPM_HOME
