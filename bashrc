#!/usr/bin/env bash

# enable VIM key bindings
set -o vi

# show vi mode as cursor shape: bar = insert, block = normal
bind 'set show-mode-in-prompt on'
bind 'set vi-ins-mode-string "\1\e[5 q\2"'
bind 'set vi-cmd-mode-string "\1\e[2 q\2"'

# set VIM as editor of choice
export EDITOR=vim

# set bash history options
HISTCONTROL=ignorespace
HISTTIMEFORMAT="%Y-%m-%d %T "
HISTSIZE=32768
HISTFILE="$HOME/.bash_history"
SAVEHIST=$HISTSIZE
shopt -s histappend

# let ** match across directories, like vim's path+=**
shopt -s globstar 2>/dev/null

# load shell dotfiles, use:
# ~/.path to set $PATH for host
# ~/.extra to customize for host
for file in ~/.{path,extra}; do
    [ -r "$file" ] && [ -f "$file" ] && source "$file";
done;
unset file;

# drop duplicate PATH entries (nested login shells re-prepend);
# keep first occurrence so prepended dirs still win
PATH=$(printf %s "$PATH" | awk -v RS=: -v ORS=: '!seen[$0]++')
PATH=${PATH%:}

# refresh dotfile links on Windows (skip in Claude Code sessions)
if [ "$MSYSTEM" == "MINGW64" ] && [ -z "$CLAUDECODE" ] ; then
    $HOME/dotfiles/bsdots -b
fi

# allow aliases to be sudo'ed
alias sudo='sudo '

# switch quickly to super user
alias ssu='sudo su -'

# show path
alias path='echo -e ${PATH//:/\\n}'

# clear screen (with sysinfo banner when available)
if command -v fastfetch >/dev/null 2>&1; then
    alias c='clear && fastfetch'
else
    alias c='clear'
fi

# protect accidental overwrites
alias cp='cp -i'
alias mv='mv -i'

# cd shortcuts
dots="."
target=""
for i in {1..5}; do
    dots="${dots}."
    target="${target}../"
    alias "$dots"="cd $target"
done
unset dots target


# ls shortcuts
if [[ "$OSTYPE" == "darwin"* ]]; then # macOS
    ls_options='-G -D "%Y-%m-%d %H:%M"'
else # linux
    ls_options='--color --time-style=long-iso'
fi
alias ls="ls ${ls_options}"
alias ll="ls -l ${ls_options}"
alias l="ls -la ${ls_options}"

# cd / ls combo
cdd() {
    cd "${1:-$HOME}" && l
}

# dirs / pushd shortcuts
d() {
    if [[ -z "$1" ]]; then
        # on no arg, just dirs
        printf "\033[90mexec: dirs -v\033[0m\n"
        dirs -v
    elif [[ "$1" =~ ^[0-9]+$ ]]; then
        # given a number arg, pushd + to it!
        printf "\033[90mexec: pushd +%s\033[0m\n" "$1"
        pushd +"$1" > /dev/null
        l
    else
        # give a path, fallback to standard cd and list
        cd "$1" && l
    fi
}
for i in {1..9}; do alias "d$i"="d $i"; done

# git shortcuts
alias g="git"
alias gs="git status"
alias gl="git log -10 --oneline"
alias gd="git diff"
alias gds="git diff --stat"
alias gc="git commit"
alias gca="git commit --all"
alias ga="git commit --amend"
gps() {
  git push origin "$(git symbolic-ref --short HEAD)"
}

gpl() {
  git pull origin "$(git symbolic-ref --short HEAD)"
}

# Ana - interactive partner session
alias a="agy"

# aa - quick headless question, lean context, fast model
aa() {
    if [ $# -eq 0 ]; then
        echo "usage: aa <question>" >&2
        return 1
    fi
    agy -p "[Read-only lookup: you do not have permission to edit/write files or run arbitrary shell commands. Only inspect files using view_file or pre-approved read tools (rg, grep, find, cat, ls, git). Answer directly and concisely.] $*" \
        --model gemini-3.8-flash-low \
        --disable-slash-commands \
        --add-dir "$HOME"
}

# Jaz - interactive partner session
alias j="claude"

# jj - quick headless question, lean context, fast model
jj() {
    if [ $# -eq 0 ]; then
        echo "usage: jj <question>" >&2
        return 1
    fi
    claude -p "$*" \
        --model haiku \
        --safe-mode \
        --add-dir "$HOME" \
        --tools Read Glob Grep Bash \
        --append-system-prompt "You are Jaz - sharp, direct, economical, an intellectual peer not an assistant. Always inspect the actual files on this system before answering; never answer from general knowledge about how things usually work. Never reproduce secret material - private keys, tokens, passwords, API credentials. Name the file and say it holds secrets instead. Answer the question and stop. No preamble, no restating the question, no offers of follow-up work, no hedging, no padding. If something you found is genuinely worth flagging - a footgun, a contradiction, something broken or redundant - say it in one line. If nothing is, say nothing extra. Plain hyphens, never em dashes." \
        --no-session-persistence
}

# sqlite shortcuts
alias sq="sqlite3"

# bat and fd aliases for debian
if [ -f /etc/debian_version ]
then
    alias bat="batcat"
    alias fd="fdfind"
fi

# vim shortcuts
alias v="vim"

# grep shortcuts
if [[ "$OSTYPE" == "darwin"* ]]; then # macOS
    alias G="ggrep -E --color"
    alias GR="ggrep -rE --color"
else # linux
    alias G="grep -E --color"
    alias GR="grep -rE --color"
fi

# fzf - enable shell integration with previews (Ctrl-/ toggles), i.e.
#   Ctrl-R  Remember bash command
#   Ctrl-T  select Target file
#   Alt-C   Change to directory
if command -v fzf &>/dev/null; then
    eval "$(fzf --bash 2>/dev/null)"

    # previews need bat, else stick with defaults;
    # type -P skips aliases, as on debian bat is only an alias
    bat_cmd=""
    if type -P batcat &>/dev/null; then
        bat_cmd="batcat"
    elif type -P bat &>/dev/null; then
        bat_cmd="bat"
    fi
    if [ -n "$bat_cmd" ]; then
        dir_preview="ls -la {}"
        file_preview="$bat_cmd --color=always --style=numbers {}"
        any_preview="[ -d {} ] && $dir_preview || $file_preview"
        cmd_window="--preview-window up:3:hidden:wrap"
        toggle="--bind 'ctrl-/:toggle-preview'"

        export FZF_CTRL_R_OPTS="--preview 'echo {}' $cmd_window $toggle"
        export FZF_CTRL_T_OPTS="--preview '$any_preview' $toggle"
        export FZF_ALT_C_OPTS="--preview '$dir_preview' $toggle"
        unset dir_preview file_preview any_preview cmd_window toggle
    fi
    unset bat_cmd
fi

# Smart Zettelkasten Controller (via ~/zk symlink)
z() {
    local ZK_LINK="$HOME/zk"
    local ZK_BIN="$ZK_LINK/zz"
    if [ $# -eq 0 ]; then
        # No arguments: Jump to the symlinked dir and open index
        cd "$ZK_LINK" && vim index.md
    else
        # Arguments provided: Run the 'zz' controller
        "$ZK_BIN" "$@"
    fi
}

# set prompt - from anishathalye/dotfiles/bash/prompt.bash
ATTRIBUTE_BOLD='\[\e[1m\]'
ATTRIBUTE_REVERSE='\[\e[7m\]'
ATTRIBUTE_RESET='\[\e[0m\]'
COLOR_DEFAULT='\[\e[39m\]'
COLOR_RED='\[\e[91m\]'
COLOR_GREEN='\[\e[32m\]'
COLOR_YELLOW='\[\e[33m\]'
COLOR_BLUE='\[\e[34m\]'
COLOR_MAGENTA='\[\e[35m\]'
COLOR_CYAN='\[\e[36m\]'
COLOR_GRAY='\[\e[90m\]'

machine_name() {
    if [[ -f $HOME/.name ]]; then
        cat $HOME/.name
    elif [[ $MSYSTEM == MINGW64 ]]; then
        hostname
    else
        hostname -f
    fi
}

is_ssh_session() {
  [[ -n "$SSH_TTY" ]] && return 0
  [[ -n "$SSH_CONNECTION" ]] && return 0

  if [[ $MSYSTEM == MINGW64 ]]; then
      return 1
  fi

  # walk up the process tree looking for sshd
  local pid=$$
  while [[ $pid -gt 1 ]]; do
    local parent comm
    parent=$(ps -o ppid= -p "$pid" 2>/dev/null)
    parent=${parent//[!0-9]/}
    [[ -z "$parent" ]] && break

    comm=$(ps -o comm= -p "$parent" 2>/dev/null)
    [[ "$comm" == "sshd" ]] && return 0

    pid=$parent
  done

  return 1
}

# cache SSH session status (doesn't change mid-session)
if is_ssh_session; then
    _IS_SSH_SESSION=1
else
    _IS_SSH_SESSION=0
fi

parse_git_branch() {
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      return
  fi

  local branch count display

  branch=$(git symbolic-ref --short HEAD 2>/dev/null || git describe --tags --exact-match 2>/dev/null)

  # count all changes: staged, modified, deleted, untracked
  count=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')

  if [ "$count" -gt 0 ]; then
    echo " • ${COLOR_YELLOW}${branch} ±${count}"
  else
    echo " • ${branch}"
  fi
}

update_prompt() {
    # highlight the user name when logged in as root, use # prompt
    if [[ "$EUID" -eq 0 ]]; then
        userStyle="${ATTRIBUTE_REVERSE}${COLOR_CYAN}"
        promptChar="#"
    else
        userStyle="${COLOR_CYAN}"
        promptChar="\$"
    fi;

    # highlight the hostname when connected via SSH.
    if [[ "$_IS_SSH_SESSION" -eq 1 ]]; then
        hostStyle="[ssh] ${ATTRIBUTE_BOLD}${COLOR_MAGENTA}"
    else
        hostStyle="${COLOR_MAGENTA}"
    fi;

    # display virtual environment when active
    if [[ -n "$VIRTUAL_ENV" ]]; then
        venv=" • ${VIRTUAL_ENV##*/}"
    else
        venv=""
    fi

    PS1="${COLOR_BLUE}:${COLOR_DEFAULT} ${userStyle}\u${COLOR_DEFAULT}${ATTRIBUTE_RESET} ${COLOR_GREEN}at${COLOR_DEFAULT} ${hostStyle}$(machine_name)${ATTRIBUTE_RESET}${COLOR_DEFAULT} ${COLOR_GREEN}in${COLOR_DEFAULT} ${COLOR_GRAY}\w$(parse_git_branch)${COLOR_GRAY}${venv}${COLOR_DEFAULT}\n\$(if [ \$? -ne 0 ]; then echo \"${COLOR_RED}!${COLOR_DEFAULT} \"; fi)${COLOR_BLUE}${promptChar}${COLOR_DEFAULT} ${ATTRIBUTE_RESET}"
    PS2="${COLOR_BLUE}>>${COLOR_DEFAULT} "
}

PROMPT_DIRTRIM=3

# save history on each command, so new panes see every pane's history
PROMPT_COMMAND="history -a; update_prompt"

# tell Windows Terminal the cwd, so duplicated panes open here
if [[ $MSYSTEM == MINGW64 ]]; then
    PROMPT_COMMAND+="; report_cwd_to_wt"
    report_cwd_to_wt() { printf '\e]9;9;%s\e\\' "$(cygpath -w "$PWD")"; }
fi

# show sysinfo in interactive shells
if [[ $- == *i* ]] && command -v fastfetch >/dev/null 2>&1; then
    fastfetch
fi
