if [[ -o interactive ]]; then
  return 0
fi

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  path=("$HOME/.local/bin" $path)
fi
if [[ -f "$HOME/.vite-plus/env" ]]; then
  source "$HOME/.vite-plus/env"
fi

# Scripts can inherit a different project's Node.js even with MISE_SHELL set.
mise_shims="${MISE_DATA_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/mise}/shims"
path=("$mise_shims" "${(@)path:#$mise_shims}")
unset mise_shims
