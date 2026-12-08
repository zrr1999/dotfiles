# Dotfiles

使用 `yadm` 管理的个人 dotfiles，用来在 macOS、Arch Linux、Debian/Ubuntu 上快速恢复一致的 shell、Git 和开发环境。

## 用户程序管理

`yadm` 继续管理所有 dotfiles。`~/.config/nixfiles` 只是原 x-cmd 用户程序清单的 Nix 替代，不包含设备模型、Home Manager、nix-darwin 或 NixOS 配置。

在普通 Git checkout 里，以下命令只做求值或构建验证。

```bash
mise run nix-check
mise run nix-build
mise run nix-verify
```

实际安装由 yadm bootstrap 创建的 `dotfiles-cli` 用户 profile 完成；Nix 不接管任何系统或 dotfiles 配置。

通用 npm 配置由 yadm 管理在 `~/.config/npm/npmrc`，并通过 `NPM_CONFIG_GLOBALCONFIG` 生效。`~/.npmrc` 只保留 `npm login` 写入的本机认证信息，已从 Git 忽略。

## 快速开始

### 前置条件

- `curl`
- `git`
- 可联网环境

### 一键安装（推荐）

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/zrr1999/dotfiles/main/install.sh)
```

`install.sh` 会临时下载 `yadm`、clone 本仓库、执行 `yadm bootstrap`，最后清理临时文件。

### 手动使用 yadm

```bash
PATH="/usr/bin:/bin:$PATH" curl -fLo /tmp/yadm https://github.com/TheLocehiliosan/yadm/raw/master/yadm \
&& chmod a+x /tmp/yadm \
&& /tmp/yadm clone https://github.com/zrr1999/dotfiles.git \
&& /tmp/yadm bootstrap \
&& rm /tmp/yadm
```

## Bootstrap 会做什么

1. 通过 `yadm clone` 拉下仓库，并自动执行 `post_clone` hook。
2. 在首次 clone 时收窄 sparse-checkout，只保留顶层入口文件。
3. 在非容器的 root 环境下，提示创建 `zrr` 用户并配置 sudo。
4. 先按平台安装基础包，再补齐通用 CLI、语言工具链和少量独立二进制。
5. 运行 `yadm alt` 应用模板和系统差异配置。

## Git 与 gix

- `git` 保持原生 Git，不做别名替换。
- `gix` 作为单独工具安装，需要时显式执行 `gix ...`。
- 不假设 `gix` 与 Git 完全兼容；涉及常见 Git 工作流时默认直接使用 `git`。

## 工具安装

- 基础系统包：macOS 走 `brew`，Arch Linux 走 `pacman`，Ubuntu 走 `apt`
- 通用 CLI 由 Nix 的 `dotfiles-cli` profile 安装。
- mise 管理 Node.js、uv、prek、Ruff、ty 和 Gitleaks。
- bootstrap 安装独立版 [Vite+ CLI](https://viteplus.dev/guide/global-cli)，由 `vp` 管理 pnpm。项目用 `package.json` 的 `packageManager` 固定版本，其他目录使用 bootstrap 设置的默认版本。
- 其余 Python CLI 通过 `uv tool` 安装。
- Rust CLI：用 `rustup` 准备 `cargo`，优先 `cargo-binstall`
- 独立二进制：`nexttrace` 直接从 release 下载

### mise 与项目版本

交互式 zsh 在设置好 `PATH` 后激活 mise。进入项目时，`mise.toml` 中指定的版本优先，
离开后恢复 [全局默认版本](.config/mise/config.toml)。`pre-commit` 是 `prek` 的兼容别名。
更新配置后运行 `exec zsh -l`，避免旧 shell 保留原来的 `uvx` 别名。

```bash
mise ls --current
mise which prek
vp env which pnpm
prek --version
```

bootstrap 会把[脚本环境](.config/zsh/.script-env.zsh)的加载入口追加到现有的
`~/.zshenv` 和 `~/.zprofile`。非交互式 `zsh -c` 和 `zsh -lc` 通过 mise 的 shim
选择 Node.js，通过 Vite+ 选择 pnpm。其他 shell 可以加载 `. "$HOME/.vite-plus/env"`，
再用 `mise exec -- <命令>` 运行项目工具。

升级 mise 管理的全局工具时，修改
`~/.config/mise/config.toml`，然后同步三个平台的锁文件和本机安装。

```bash
mise lock --global --platform macos-arm64,linux-arm64,linux-x64
mise install --cd "$HOME" --locked
```

将 `config.toml` 和 `mise.lock` 一起纳入 yadm。

## 凭据与 fnox

凭据由 fnox 管理，Zsh 启动和切换目录时自动加载配置。bootstrap 仅安装固定版本的 fnox 和 age，
凭据单独配置。全局配置位于 `~/.config/fnox/config.toml`，age 私钥位于同目录的 `age.txt`；
两者均只保存在本机，不由 yadm 同步。目录权限应为 `0700`，配置和私钥权限应为 `0600`。
新机器可按 [fnox age 指南](https://fnox.jdx.dev/providers/age) 初始化全局配置与密钥。

添加凭据使用隐藏输入提示，避免在命令参数中填写秘密：

```bash
fnox set MY_TOKEN --global --provider age
fnox exec --profile PROFILE -- command
```

指定 profile 会在默认变量上叠加该组；仅加载该组时加 `--no-defaults`。
项目可以维护自己的 fnox 配置，离开目录时恢复此前的环境。
备份加密配置时同时妥善保管私钥；仅有密文不能恢复凭据。

## 仓库内常用命令

在普通 Git checkout 中运行 `mise tasks` 查看任务。yadm 会排除仓库根目录的
`mise.toml`，避免把维护任务加载到主目录和其他项目。首次运行前请先审阅任务定义。

| 命令 | 用途 |
| --- | --- |
| `mise run install` | 重新执行 `yadm bootstrap` |
| `mise run update` | 拉取最新配置并重新应用 |
| `mise run pull` | 只拉取 dotfiles |
| `mise run verify` | 校验任务定义，运行所有 prek 检查 |
| `mise run nix-check` | 对用户 CLI flake 做全平台求值 |
| `mise run nix-build` | 构建当前平台的 CLI profile，不安装 |
| `mise run nix-verify` | 依次执行全平台求值与当前平台构建 |

## 平台说明

| 平台 | 基础系统包安装方式 | 说明 |
| --- | --- | --- |
| macOS | `brew` | 只装基础工具和少量 macOS 专属工具 |
| Arch Linux | `pacman` | 只装基础工具 |
| Debian/Ubuntu | `apt` | 只装基础工具 |

## 关键文件

- `.config/yadm/bootstrap`：主安装逻辑
- `.config/yadm/ignore`：yadm 本地工作树忽略规则，包括含认证信息的 `~/.npmrc`
- `.config/yadm/hooks/post_clone`：首次 clone 后的收尾逻辑
- `.config/nixfiles/`：替代 x-cmd 用户程序安装的最小 Nix flake
- `.config/npm/npmrc`：不含凭据的通用 npm 配置
- `.config/zsh/.aliases.zsh`：常用别名
- `.config/zsh/.functions.zsh`：常用 shell 函数
- `.gitconfig##template`：Git 模板配置
- `.config/mise/config.toml`：全局工具版本
- `mise.toml`：仓库内维护任务
- `prek.toml`：仓库校验配置

## 验证与排障

```bash
mise run verify
```

CI 会在临时 `$HOME` 和 XDG 目录里执行 `install.sh`，确认 yadm 安装后的 shell、Git 配置和 `prek` 校验入口生效。

如果安装阶段在 bootstrap 之前失败，优先确认 `curl` 和 `git` 已安装。

如果某个 `gix` 命令和预期不一致，优先直接回到 `git ...`，不要假设两者完全兼容。

## 许可证

本项目采用 MIT 许可证，详见 [LICENSE](LICENSE)。
