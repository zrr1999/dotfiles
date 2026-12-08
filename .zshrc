# global config
setopt no_nomatch
export LC_ALL=C.UTF-8
export LANG=C.UTF-8

SHELL=/bin/zsh
ZSH_THEME="robbyrussell"
ZSH_DISABLE_COMPFIX=true

ulimit -n 4096
export OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES
if [[ -o interactive ]]; then
  export GPG_TTY=$(tty)
fi

fpath+=$HOME/.zfunc

zstyle ':completion:*' menu select

# config local bin
export PATH=$PATH:$HOME/.local/bin

# Keep shared npm settings in yadm while ~/.npmrc remains local for auth tokens.
export NPM_CONFIG_GLOBALCONFIG="$HOME/.config/npm/npmrc"

[ ! -s "$HOME/.brewconfig" ] || source "$HOME/.brewconfig"

# Nix profile exposes the former x-cmd CLI set (`nixfiles#dotfiles-cli`).
if [ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
  . "$HOME/.nix-profile/etc/profile.d/nix.sh"
elif [ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

if command -v brew >/dev/null 2>&1; then
  fpath+=$(brew --prefix)/share/zsh/site-functions
  export HOMEBREW_BOTTLE_DOMAIN=https://mirrors.ustc.edu.cn/homebrew-bottles
fi
if [[ -o interactive ]] && ((${SHLVL:-1} == 1)) && command -v fastfetch >/dev/null 2>&1 && [[ "${DOTFILES_FASTFETCH:-1}" == "1" ]]; then
  fastfetch
fi

source $HOME/.config/zsh/.zi.zsh
source $HOME/.config/zsh/.aliases.zsh
source $HOME/.config/zsh/.functions.zsh

# config some tools in .dotconfig
for file in $HOME/.config/zsh/dotconfig/.*; do
  if [ -f "$file" ]; then
    source "$file"
  fi
done

# pnpm 11 uses PNPM_HOME/bin for new global shims; older installs used
# PNPM_HOME directly. Keep both during migration and prefer the new layout.
if [[ -z "${PNPM_HOME:-}" ]]; then
  if [[ "$OSTYPE" == darwin* ]]; then
    export PNPM_HOME="$HOME/Library/pnpm"
  else
    export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
  fi
fi
pnpm_dirs=("$PNPM_HOME/bin" "$PNPM_HOME")
path=("${pnpm_dirs[@]}" "${(@)path:|pnpm_dirs}")
unset pnpm_dirs

export STARSHIP_CONFIG="$HOME/.config/starship.toml"

# config cargo
export PATH=$HOME/.cargo/bin:$PATH
if command -v sccache >/dev/null 2>&1; then
  export RUSTC_WRAPPER=sccache
fi

# config mojo
export MODULAR_HOME="$HOME/.modular"
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:$HOME/.local/lib/arch-mojo
export PATH=$PATH:$HOME/.modular/pkg/packages.modular.com_max/bin/

if [[ -f "$HOME/.vite-plus/env" ]]; then
  source "$HOME/.vite-plus/env"
fi

# zsh-defer eval "$(atuin init zsh --disable-up-arrow)"
if [[ -o interactive ]] && command -v ssh-add >/dev/null 2>&1 && [[ -n "${SSH_AUTH_SOCK:-}" ]]; then
  # Avoid recursively scanning ~/.ssh on every shell startup.
  zsh-defer '
    for key in "$HOME"/.ssh/id_*; do
      [[ -f "$key" ]] || continue
      [[ "$key" == *.pub ]] && continue
      ssh-add "$key" >/dev/null 2>&1
    done
  '
fi

if command -v fnox >/dev/null 2>&1; then
  eval "$(fnox activate zsh)"
  eval "$(fnox hook-env -s zsh)"
fi

# Activate after other PATH changes so project tools take precedence.
if [[ -x "$HOME/.local/bin/mise" ]]; then
  eval "$("$HOME/.local/bin/mise" activate zsh)"
elif command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi
