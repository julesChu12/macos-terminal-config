#!/usr/bin/env bash
# 在新机器上还原 macOS 终端配置：把仓库里的文件软链到 $HOME
# 用法： bash install.sh          # 建软链（已存在且内容不同的普通文件会先备份）
#        bash install.sh --dry    # 只打印将要做什么
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY=0
[[ "${1:-}" == "--dry" ]] && DRY=1

# 仓库相对路径 -> $HOME 下的相对目标路径
declare -a PAIRS=(
  "zshrc:.zshrc"
  "zprofile:.zprofile"
  "p10k.zsh:.p10k.zsh"
  "gitconfig:.gitconfig"
  "starship.toml:.config/starship.toml"
  "kaku/kaku.lua:.config/kaku/kaku.lua"
)

echo "repo: $REPO_DIR"
for pair in "${PAIRS[@]}"; do
  src="$REPO_DIR/${pair%%:*}"
  dst="$HOME/${pair##*:}"
  [[ -e "$src" ]] || { echo "  跳过：$src 不存在"; continue; }

  if [[ -L "$dst" ]]; then
    cur="$(readlink "$dst")"
    if [[ "$cur" == "$src" ]]; then
      echo "  已是目标软链：$dst -> $src"
      continue
    fi
    if [[ $DRY -eq 1 ]]; then
      echo "  将更新软链：$dst ($cur -> $src)"
      continue
    fi
    ln -sfn "$src" "$dst"
    echo "  ✔ 已更新软链：$dst -> $src"
    continue
  fi

  if [[ $DRY -eq 1 ]]; then
    echo "  将执行：$dst -> $src"
    continue
  fi

  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" ]]; then
    if cmp -s "$src" "$dst"; then
      ln -sfn "$src" "$dst"
      echo "  ✔ 已替换为软链（原文件内容一致）：$dst -> $src"
      continue
    fi
    ts="$(date +%Y%m%d-%H%M%S)"
    mv "$dst" "$dst.bak-$ts"
    echo "  已备份：$dst.bak-$ts"
  fi
  ln -sfn "$src" "$dst"
  echo "  ✔ $dst -> $src"
done

cat <<'EOF'

完成。可按需手动配置（不纳入本仓库）：
  1. 密钥文件：
       mkdir -p ~/.config && chmod 700 ~/.config
       touch ~/.config/secrets.env && chmod 600 ~/.config/secrets.env
     把 export XXX_API_KEY="..." 写进去（~/.zshrc 顶部会自动 source）

  2. 本机私有扩展：
       touch ~/.zshrc.local
     把机器相关的私有 PATH / 代理 / 脚本写进去（~/.zshrc 末尾会自动 source）

  3. 依赖工具（按需）：
       brew install starship nvm gh
       oh-my-zsh + powerlevel10k + zsh-autosuggestions + zsh-syntax-highlighting
       gvm（Go）、Kaku（终端）

  4. 重开终端生效。
EOF
