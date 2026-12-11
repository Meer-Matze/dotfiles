# dotfiles

集中管理 zsh、Neovim、fastfetch、git、bat、tealdeer、lf、ssh 的个人配置，通过符号链接安装到系统路径。

## 目录结构

```
dotfiles/
├── install.sh             # 安装脚本（幂等，自动备份现有配置）
├── zsh/                   # -> ~/.config/zsh
│   ├── .zshenv.bootstrap  # -> ~/.zshenv（ZDOTDIR 引导）
│   ├── .zshenv .zshrc aliases.zsh bindings.zsh fzf.zsh
│   └── plugins.zsh prompt.zsh starship.toml
├── nvim/                  # -> ~/.config/nvim
│   ├── init.lua
│   └── lua/{basic,keybindings,plugins,colorscheme}.lua
│       └── plugin-config/{nvim-tree,bufferline,lualine}.lua
├── fastfetch/             # -> ~/.config/fastfetch
│   └── config.jsonc
├── git/                   # -> ~/.config/git
│   ├── config             # 通用 git 配置（入库）
│   └── setup-local.sh     # 交互式生成/更新本机私有配置（不入库）
├── bat/                   # -> ~/.config/bat
│   └── config             # 主题与语法映射
├── tealdeer/              # -> ~/.config/tealdeer
│   └── config.toml        # tldr 样式与自动更新
├── lf/                    # -> ~/.config/lf
│   └── icons              # 文件图标定义（lf 本体需另行安装）
└── ssh/                   # -> ~/.ssh/config（仅链接该文件）
    └── config             # SSH 客户端配置，不含私钥/known_hosts
```

| 仓库路径 | 系统路径 | 说明 |
|---|---|---|
| `zsh/` | `~/.config/zsh` | `ZDOTDIR` 指向此处 |
| `zsh/.zshenv.bootstrap` | `~/.zshenv` | 系统没有配置 `ZDOTDIR` 时自动接管 |
| `nvim/` | `~/.config/nvim` | packer 管理插件（插件本体不入库） |
| `fastfetch/` | `~/.config/fastfetch` | 单文件配置 |
| `git/` | `~/.config/git` | 通用配置入库；个人/机器隐私信息放 `config.local`（不入库） |
| `bat/` | `~/.config/bat` | bat 主题、tab 与语法映射 |
| `tealdeer/` | `~/.config/tealdeer` | tldr 样式与自动更新设置 |
| `lf/` | `~/.config/lf` | 文件图标定义（lf 本体需另行安装） |
| `ssh/config` | `~/.ssh/config` | 仅 SSH 客户端配置，不含私钥与 `known_hosts` |

## 依赖

Arch：

```sh
paru -S zsh neovim fastfetch eza bat fd fzf zoxide starship ripgrep
```

Fedora：

```sh
sudo dnf install zsh neovim fastfetch eza bat fd-find fzf zoxide ripgrep
# starship 若仓库未提供，可用官方脚本安装
curl -sS https://starship.rs/install.sh | sh
```

Ubuntu / Debian：

```sh
sudo apt install zsh neovim fastfetch eza bat fd-find fzf ripgrep
# zoxide、starship 需单独安装
curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
curl -sS https://starship.rs/install.sh | sh
# Ubuntu 的二进制名不同，做软链（~/.local/bin 已在 PATH 中）
ln -s "$(which batcat)" ~/.local/bin/bat
ln -s "$(which fdfind)" ~/.local/bin/fd
```

macOS：

```sh
brew install zsh neovim fastfetch eza bat fd fzf zoxide starship ripgrep
```

## 安装

```sh
git clone https://github.com/Meer-Matze/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
exec zsh        # 或新开终端
```

脚本行为：

1. 现有的 `~/.config/{zsh,nvim,fastfetch,git,bat,tealdeer,lf}`、`~/.ssh/config`、`~/.zshenv`
   会被**移动**到 `~/.dotfiles-backup/<时间戳>/`（保留原相对路径，例如
   `.config/bat/config`、`.ssh/config`），不会删除任何配置；
2. 建立 9 个符号链接（重复执行安全，已链接的会跳过）；
3. 创建 `~/.local/state/zsh` 与 `~/.cache/zsh`；
4. 检测到旧版 `~/.gitconfig`（非链接）时会自动备份，避免与 `~/.config/git/config` 重复生效；
5. **不需要 sudo**，也不修改系统文件。

如果登录 shell 还不是 zsh：

```sh
chsh -s "$(command -v zsh)"   # 需要输入密码；也可用 ./install.sh --chsh
```

### zsh 首次启动

`plugins.zsh` 会把 5 个插件（fzf-tab、zsh-autosuggestions、zsh-vi-mode、
fast-syntax-highlighting、zsh-history-substring-search）自动 clone 到
`~/.local/share/zsh/plugins/`，不放在配置目录里，也不需要纳入仓库。

### Neovim 首次启动

插件由 [packer.nvim](https://github.com/wbthomason/packer.nvim) 管理。新机器上先装 packer：

```sh
git clone --depth 1 https://github.com/wbthomason/packer.nvim \
  ~/.local/share/nvim/site/pack/packer/start/packer.nvim
```

然后启动 `nvim`，执行 `:PackerSync` 安装插件。

### Git 配置

通用配置在 `git/config`（已纳入仓库），只放无隐私的通用选项。
个人/机器相关信息（`user.name`、`user.email`、`credential.helper` 等）放在
`~/.config/git/config.local`，该文件被 `.gitignore` 忽略，不会入库。

推荐用交互脚本生成/更新（隐私信息手动输入，**直接回车 = 不修改该项**）：

```sh
./git/setup-local.sh
```

脚本会逐项提示并给出示例，例如：

- `user.name`：`Your Name`
- `user.email`：`you@example.com`
- `credential.helper`：`cache --timeout=3600` 或 `/path/to/git-credential-manager`

`install.sh` 在交互式运行时也会提示是否执行该脚本；非交互模式会打印手动执行命令。
这样可以避免把姓名、邮箱或 WSL/Windows 专用凭据助手路径同步到仓库/其他机器。

## 日常使用

- 所有配置都是符号链接，**直接编辑 `~/.config/zsh`、`~/.config/nvim` 等目录
  即等于修改本仓库**，改完在仓库里 `git commit` 即可。
- zsh 的机器私有配置写入 `~/.config/zsh/local.zsh`（已忽略，不入库）。
- 更新 zsh 插件：`zplugin-update`。
- 上游 zsh 配置已内嵌（来源：[radleylewis/zsh](https://github.com/radleylewis/zsh)，MIT），
  原仓库的后续更新不会自动合并，可按需手动对比。

## 卸载 / 回滚

```sh
rm ~/.zshenv ~/.ssh/config
rm ~/.config/{zsh,nvim,fastfetch,git,bat,tealdeer,lf}
# 然后从备份恢复（把 <时间戳> 换成实际的；备份保留了原相对路径）
cp -a ~/.dotfiles-backup/<时间戳>/. ~/
```

## 说明

- 不纳入仓库的内容：zsh 插件（`~/.local/share/zsh/plugins/`）、
  `~/.local/state/zsh`（history）、`~/.cache/zsh`、`local.zsh`、
  `git/config.local`（机器相关的凭据助手等）、SSH 私钥与 `known_hosts`。
- 本仓库的 zsh 部分基于 [radleylewis/zsh](https://github.com/radleylewis/zsh)（MIT License，
  Copyright (c) 2026 Radley Sidwell-Lewis），已做本地修改。
