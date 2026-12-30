# macos-terminal-config

macOS 开发环境的终端与 Shell 配置（Zsh + Powerlevel10k + Starship + Kaku + Git）。

本地存放于隐藏目录 `~/.macos-terminal-config`（防误删），通过**软链**映射到 `$HOME`，改一处即生效。

## 目录结构

```
~/.macos-terminal-config/
├── zshrc           -> ~/.zshrc                    Zsh 主配置（PATH 去重、单次 compinit、nvm 懒加载、p10k）
├── zprofile        -> ~/.zprofile                 登录 shell 路径
├── p10k.zsh        -> ~/.p10k.zsh                 Powerlevel10k 提示符样式
├── gitconfig       -> ~/.gitconfig                Git 全局配置（SSH 优先、gh 凭据、中文路径不转义）
├── starship.toml   -> ~/.config/starship.toml     Starship 提示符配置
├── kaku/kaku.lua   -> ~/.config/kaku/kaku.lua     Kaku 终端配置（配色、标准 Vim TUI 阅读模式、系统状态栏）
├── install.sh                                     新机器一键还原 / 重建软链
└── .gitignore                                     排除密钥、本机私有扩展与备份文件
```

## 设计要点

1. **密钥与本机配置隔离**
   - API Key / Token 放在 `~/.config/secrets.env`（`chmod 600`），由 `zshrc` 顶部自动加载。
   - 机器相关的私有脚本/代理配置放在 `~/.zshrc.local`，由 `zshrc` 末尾自动加载，不纳入本仓库。
2. **快速启动（实测 ~0.29s）**
   - Docker 补全路径置于 `oh-my-zsh.sh` 之前，确保 `compinit` 只执行一次。
   - `nvm` 启动时直接把默认 Node 版本加入 `PATH`（`node` / `npm` 开箱即用），首次调用 `nvm` 时再懒加载 `nvm.sh`。
   - `typeset -U path PATH` 保证 `PATH` 自动去重。
3. **Kaku 终端增强**
   - 顶部状态栏展示 CPU / RAM / Disk / 网速 / 时间。
   - `Ctrl+l` + `[` 进入阅读模式：普通终端进原生 Vim Copy Mode，全屏 TUI 进 `tui_read`（`Ctrl+U`/`Ctrl+D` 与 `Ctrl+B`/`Ctrl+F` 翻页，`k`/`j` 逐行滚动，切 Tab/分屏或退出 TUI 时自动退出）。
   - 可选的 `~/.config/imeswitch/kaku.lua` 使用 `pcall` 加载，新机器未安装时优雅降级。

## 在新机器上还原

```bash
git clone git@github.com:julesChu12/macos-terminal-config.git ~/.macos-terminal-config
bash ~/.macos-terminal-config/install.sh        # 加 --dry 先预演
```

`install.sh` 会自动创建父目录、更新失效或指向旧路径的软链；对已存在且内容不同的普通文件会先加时间戳备份，不会直接覆盖。

## 依赖

- macOS + Homebrew
- Zsh + Oh My Zsh + Powerlevel10k + `zsh-autosuggestions` + `zsh-syntax-highlighting`
- Kaku + Starship（可选）
- `nvm`（Node）、`gvm`（Go）、`gh`（GitHub CLI）
