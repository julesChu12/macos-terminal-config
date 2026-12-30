# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Homebrew（放顶部，确保 brew 的 bin 优先于系统 /usr/bin）
eval "$(/opt/homebrew/bin/brew shellenv)"

# 路径去重：后续所有 PATH 追加自动去重（保留首次出现位置）
typeset -U path PATH

# 私有密钥单独存放（600 权限），不入仓库
[[ -f "$HOME/.config/secrets.env" ]] && source "$HOME/.config/secrets.env"

# PostgreSQL 客户端 psql（libpq 是 keg-only，不会自动链进 /opt/homebrew/bin）
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# Docker Desktop 补全放在 oh-my-zsh 之前，避免 compinit 重复执行两次
[[ -d "$HOME/.docker/completions" ]] && fpath=("$HOME/.docker/completions" $fpath)

# Oh My Zsh + Powerlevel10k
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git macos brew docker zsh-autosuggestions zsh-syntax-highlighting)
source "$ZSH/oh-my-zsh.sh"

# Go (gvm 会自动注入当前 Go 版本的 GOROOT/bin 与 GOPATH/bin)
[[ -s "$HOME/.gvm/scripts/gvm" ]] && source "$HOME/.gvm/scripts/gvm"

# Node (nvm)：启动时直接将默认 Node 版本加入 PATH，仅首次调用 nvm 时懒加载 nvm.sh
export NVM_DIR="$HOME/.nvm"
() {
  local ver=""
  [[ -r "$NVM_DIR/alias/default" ]] && ver="$(<"$NVM_DIR/alias/default")"
  if [[ -n "$ver" && -d "$NVM_DIR/versions/node/$ver/bin" ]]; then
    export PATH="$NVM_DIR/versions/node/$ver/bin:$PATH"
  else
    local bins=("$NVM_DIR"/versions/node/*/bin(NOn))
    (( ${#bins} )) && export PATH="${bins[1]}:$PATH"
  fi
}
nvm() {
  unset -f nvm
  [[ -s "/opt/homebrew/opt/nvm/nvm.sh" ]] && source "/opt/homebrew/opt/nvm/nvm.sh"
  nvm "$@"
}

# Powerlevel10k 样式配置
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# 用户级工具与常用别名
export PATH="$HOME/.local/bin:$PATH"
alias vim='nvim'
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# 局域网与本机地址不走代理
export no_proxy=localhost,127.0.0.1,::1,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12

# Kaku Shell Integration
[[ ":$PATH:" != *":$HOME/.config/kaku/zsh/bin:"* ]] && export PATH="$HOME/.config/kaku/zsh/bin:$PATH" # Kaku PATH Integration
[[ -f "$HOME/.config/kaku/zsh/kaku.zsh" ]] && source "$HOME/.config/kaku/zsh/kaku.zsh" # Kaku Shell Integration

# Rust / Rustup / Cargo（国内镜像 rsproxy.cn）
export RUSTUP_DIST_SERVER="https://rsproxy.cn"
export RUSTUP_UPDATE_ROOT="https://rsproxy.cn/rustup"
export PATH="$HOME/.cargo/bin:/opt/homebrew/opt/rustup/bin:$PATH"

# 本机私有扩展（不入仓库，按需在 ~/.zshrc.local 中追加机器相关配置）
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
