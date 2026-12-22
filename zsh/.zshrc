# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# ZSH_THEME="powerlevel10k/powerlevel10k"
# ZSH_THEME="spaceship"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git
          gh
          pip
          golang
          rust
          docker docker-compose vscode aws nmap
          fzf
          zsh-autosuggestions history-substring-search command-not-found 
          # zsh-syntax-highlighting zsh-completions
)

export PATH="/home/krisz/.local/bin:$PATH"
export GOROOT=/usr/local/go
export GOPATH=$HOME/go
export PATH=$GOPATH/bin:$GOROOT/bin:$PATH
export PATH="$PATH:/opt/nvim-linux64/bin"


source $ZSH/oh-my-zsh.sh
# User configuration

# export MANPATH="/usr/local/man:$MANPATH"


# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

alias ls='eza --icons --group-directories-first'
alias la='ls -a'
alias ll='ls -l@gh --color-scale=all'
alias cat='batcat --plain --paging=never'

fpath=(~/.zsh/completions $fpath)
# autoload -Uz compinit && compinit  # making autoload cached saves ~400ms
autoload -Uz compinit
compinit -d ~/.zsh/.zcompdump-$ZSH_VERSION -C
alias fman='comgpen -c | fzf | xargs man'
alias strg='du -ah . | sort -hr | head -n 10'
alias python=python3
alias rmi='rm -i'
alias del="trash-put"
alias ldel="trash-list"
eval "$(zoxide init zsh)"

# ── LLM clipboard helpers ──────────────────────────────────────────

# YouTube transcript to clipboard
# Shared: extract transcript to stdout
_ytt_extract() {
  if [ -z "$1" ]; then return 1; fi
  rm -f /tmp/ytt_sub*
  yt-dlp --write-auto-sub --sub-lang "en-orig,en" --skip-download --sub-format json3 -o "/tmp/ytt_sub" "$1" 2>/dev/null
  local subfile=$(ls /tmp/ytt_sub*.json3 2>/dev/null | head -1)
  if [ -z "$subfile" ]; then
    echo "Error: No subtitles found. Run: yt-dlp --list-subs \"$1\"" >&2
    return 1
  fi
  python3 -c "
import json, sys
with open('$subfile') as f:
    j = json.load(f)
seen = set()
lines = []
for e in j.get('events', []):
    text = ''.join(s.get('utf8','') for s in e.get('segs',[])).strip()
    if text and text not in seen:
        seen.add(text)
        lines.append(text)
if not lines:
    sys.exit(1)
print(' '.join(lines))
"
}

# Copy transcript to clipboard
ytt() {
  if [ -z "$1" ]; then echo "Usage: ytt <youtube-url>"; return 1; fi
  if ! command -v yt-dlp &>/dev/null; then echo "Error: yt-dlp not found (pip install yt-dlp)"; return 1; fi
  echo "Downloading subtitles..."
  _ytt_extract "$1" | clip.exe && echo "Transcript copied to clipboard." || echo "Failed."
}

# Send transcript to Claude CLI
ytt-claude() {
  if [ -z "$1" ]; then
    echo "Usage: ytt-claude <youtube-url> [prompt]"
    return 1
  fi
  if ! command -v yt-dlp &>/dev/null; then echo "Error: yt-dlp not found"; return 1; fi
  if ! command -v claude &>/dev/null; then echo "Error: claude cli not found"; return 1; fi
  echo "Downloading subtitles..."
  _ytt_extract "$1" | claude -p "${2:-Summarize this transcript}"
}

# Directory tree to clipboard
lt() {
  tree -a --charset ascii -I 'node_modules|.git|__pycache__|.venv|dist' -L "${1:-2}" | clip.exe
  echo "Directory tree copied."
}

# Single file to clipboard with code fence
cf() {
  if [ -z "$1" ]; then echo "Usage: cf <file>"; return 1; fi
  printf '```%s\n%s\n```' "$1" "$(cat "$1")" | clip.exe
  echo "Copied $1 ($(wc -l < "$1") lines)"
}

# M2_HOME='/opt/apache-maven-3.9.7'
# PATH="$M2_HOME/bin:$PATH"
eval "$(starship init zsh)"
autoload -U +X bashcompinit && bashcompinit
complete -o default -C /usr/local/bin/ipinfo ipinfo
eval "$(uv generate-shell-completion zsh)"
eval "$(uvx --generate-shell-completion zsh)"
