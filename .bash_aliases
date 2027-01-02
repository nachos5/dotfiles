# general
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias c="clear"
alias ducks="sudo du -hsx * | sort -rh | head -20"
alias echopath='echo $PATH | tr : "\n"'
portarg() {
    sudo lsof -i:"$1"
    sudo lsof -tnP -i:"$1" | xargs -n 1 ps -p
}
alias bash_source='source ~/.bashrc'
alias alias_source='source ~/.bash_aliases'
alias file_count_in_dir='ls -al | wc -l'
alias source_env_session='source .env_session 2>/dev/null || true'
xo() {
    xdg-open "${1:-.}"
}
alias view_trash='ls -alh $HOME/.local/share/Trash/files $HOME/.local/share/Trash/info'

# yazi: quit with q to cd into the last directory (Q quits without cd)
y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

# apt
alias aptup='sudo apt update && sudo apt upgrade'
alias aptlist='apt list --installed'
package_info() {
    apt policy "$1"
    which "$1" && apt list --installed | grep "$1"
}
b64_encode() {
    echo -n "$1" | base64
}
b64_decode() {
    echo "$1" | base64 --decode && echo
}
pw_encode() {
    if (($# > 0)); then
        printf '%s' "$1"
    else
        cat
    fi | gpg \
        --quiet \
        --symmetric \
        --cipher-algo AES256 \
        --no-symkey-cache \
        --output - |
        base64 -w0

    echo
}

pw_decode() {
    if (($# > 0)); then
        printf '%s' "$1"
    else
        cat
    fi | tr -d '\n' |
        base64 -d |
        gpg \
            --quiet \
            --no-symkey-cache \
            --decrypt

    echo
}

# system
alias os_info_all='lsb_release -a'
alias os_info_version_codename='lsb_release -cs'
ubuntu_codename() {
    grep "UBUNTU_CODENAME" /etc/os-release | cut -d "=" -f2
}
alias systemgraphics='inxi -G'
alias increase_file_limit='ulimit -n 4096'
alias cpu_power_management='cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor'

# git
alias git_unpushed='git log --oneline origin/main..main'

alias git_cleanup_local='~/utils/scripts/git_cleanup_local.sh'

# docker
# dockerstop and dockerprune skip the "media" compose project (Jellyfin etc. in ~/media): once
# stopped or removed, its containers don't come back after a reboot.
alias dockerstop='docker ps -aq | grep -vxFf <(docker ps -aq --filter label=com.docker.compose.project=media) | xargs -r docker stop'
alias dockerrm='docker rm $(docker ps -a -q)'
alias dockerprune='docker container prune -f --filter label!=com.docker.compose.project=media && docker network prune -f --filter label!=com.docker.compose.project=media && docker image prune -f && docker builder prune -f'
alias composeup='docker compose -f compose-local.yml up --build'
alias composedown='docker compose -f compose-local.yml down'

# python
function python() {
    if [[ -z "${VIRTUAL_ENV}" ]]; then
        "$(uv python find)" "$@"
    else
        "${VIRTUAL_ENV}/bin/python" "$@"
    fi
}

function pip() {
    if [[ -z "${VIRTUAL_ENV}" ]]; then
        uv pip "$@"
    else
        "${VIRTUAL_ENV}/bin/pip" "$@"
    fi
}

if [ -z "${VENV_PATH}" ]; then
    export VENV_PATH=.venv
fi

alias envpy='source ./${VENV_PATH}/bin/activate'
alias envpy_no_error='source ./${VENV_PATH}/bin/activate 2>/dev/null || true'
djangodocker() {
    docker compose -f compose-local.yml run --rm django "$@"
}
alias dshell='djangodocker python manage.py shell_plus'
alias dmigrations='djangodocker python manage.py makemigrations'
alias dmigrate='djangodocker python manage.py migrate'
alias py_cache_clear='sudo find . -type d -name "__pycache__" -exec rm -rf {} +'
alias mypy_cache_clear='sudo find . -type d -name ".mypy_cache" -exec rm -rf {} +'
alias ruff_cache_clear='sudo find . -type d -name ".ruff_cache" -exec rm -rf {} +'
alias pytest_cache_clear='sudo find . -type d -name ".pytest_cache" -exec rm -rf {} +'
alias pypathpwd='export PYTHONPATH=$(pwd)'

# tmux
alias tmuxsource='tmux source-file ~/.tmux.conf'
alias ta='tmux a'
alias tl='tmux list-session'
alias tk='tmux kill-session'
alias tks='tmux kill-server'

# xcd was xplr-cd; kept for muscle memory, now backed by the yazi y() wrapper
alias xcd='y'

# nvim
alias n='source_env_session && envpy_no_error && nvim'
alias list_nvim_swaps='ls -al ~/.local/state/nvim/swap/*.swp'
alias remove_nvim_swaps='rm -rf ~/.local/share/nvim/swap/*.swp && rm -rf ~/.local/state/nvim/swap/*.swp'
alias null_ls_log='tail -n 200 -f ~/.cache/nvim/null-ls.log'
alias null_ls_log_clear='> ~/.cache/nvim/null-ls.log'
alias lsp_log='tail -n 200 -f ~/.local/state/nvim/lsp.log'
alias lsp_log_clear='> ~/.local/state/nvim/lsp.log'
alias db_conns='cat $HOME/.config/nvim/db_ui/connections.json | jq'
alias nvim_plugins='cd ~/.local/share/nvim'

# yarn
alias yi='yarn install'
alias yb='yarn build'
alias yd='yarn dev'
alias ys='yarn start'
alias yg='yarn generate'

# xrandr
alias xrandr_reset='xrandr -s 0'
alias xrandr_hdmi='xrandr --output HDMI-1 --auto --right-of eDP-1 --primary'
alias xrandr_hdmi_reset='xrandr --output HDMI-1 --auto --primary --scale 1x1 --transform none --panning 0x0 --output eDP-1 --auto --scale 1x1 --transform none --panning 0x0'
xrandr_hdmi_mirror_scaled() {
    local hdmi="HDMI-1"
    local edp="eDP-1"

    local hdmi_res
    hdmi_res="$(
        xrandr --query | awk -v out="$hdmi" '
      $1 == out { in_output = 1; next }
      /^[^[:space:]]/ { in_output = 0 }
      in_output && $1 ~ /^[0-9]+x[0-9]+$/ && $0 ~ /\*/ {
        print $1
        exit
      }
    '
    )"

    if [ -z "$hdmi_res" ]; then
        echo "Could not detect current resolution for $hdmi"
        return 1
    fi

    echo "Mirroring $hdmi at $hdmi_res onto scaled $edp"

    xrandr \
        --fb "$hdmi_res" \
        --output "$hdmi" --primary --scale 1x1 --transform none --panning 0x0 --pos 0x0 \
        --output "$edp" --auto --scale-from "$hdmi_res" --pos 0x0
}

# fzf
alias fzfkeys='cat ~/github/sources/fzf/shell/key-bindings.bash'

# flameshot
alias flame='flameshot gui --clipboard --pin --path ~/Pictures'

# paste rs
function pasters() {
    local file=${1:-/dev/stdin}
    curl --data-binary @"${file}" https://paste.rs
}

# terraform
alias tf='terraform'

# utils
alias xc="xclip -sel clip"

tmuxcopy() {
    local target
    target=$(tmux display-message -p -t "${TMUX_PANE:?Run tmuxcopy inside tmux}" '#{session_name}:#{window_index}.#{pane_index}') || return
    printf '%s' "$target" | xclip -selection clipboard
}

# aliases grep
function ag() {
    local search_term="$1"
    if [ -z "$search_term" ]; then
        echo "Usage: ag <search_term>"
        return 1
    fi

    echo "=== Matching Aliases ==="
    alias | grep -i "$search_term"

    echo -e "\n=== Matching Functions ==="
    # Find matching function names
    matching_functions=$(declare -F | grep -i "$search_term" | cut -d' ' -f3)

    # Show full function definitions
    if [ ! -z "$matching_functions" ]; then
        while IFS= read -r func; do
            echo -e "\n# Function: $func"
            type "$func"
        done <<< "$matching_functions"
    fi
}

# lazy
alias lzg="lazygit"
alias lzd="lazydocker"

# linux audio
alias qpwgraph='~/utils/scripts/qpwgraph.sh'

# network
alias my_public_ip_info='curl -s https://www.ipinfo.io | jq'
alias ip_leak='curl -s https://ipleak.net/json/ | jq'
function urlencode() {
    local param="$1"
    param=$(echo "$param" | jq -s -R -r @uri)
    echo "$param"
}
function dns_records() {
    domain=$1
    for type in A AAAA CNAME MX NS SOA TXT; do
        echo "Querying for $type:"
        dig +short "$domain" $type
        echo ""
    done
}

# env
alias da='direnv allow'

# Claude Code
alias claude-personal='CLAUDE_CONFIG_DIR="$HOME/.claude-personal" command claude'

# godot
alias gvim='nvim --listen ~/.cache/nvim/godot.pipe .'
