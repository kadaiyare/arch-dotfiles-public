[[ -o interactive ]] || return 0
autoload -Uz add-zsh-hook

typeset -g _terminal_history_helper="${${(%):-%N}:A:h}/project-history.py"
typeset -g _terminal_last_command='' _terminal_last_directory=''
typeset -gi _terminal_command_running=0

function _terminal_preexec {
    _terminal_command_running=1
    [[ $TERM == foot || $TERM == foot-direct ]] && printf '\033]133;C\033\\'
    _terminal_last_command=''
    # A leading space keeps the command out of both history stores.
    if [[ -n $1 && $1 != ' '* ]]; then
        _terminal_last_command=$1
        _terminal_last_directory=$PWD
    fi
    return 0
}

function _terminal_precmd {
    local exit_code=$?
    if (( _terminal_command_running )); then
        if [[ $TERM == foot || $TERM == foot-direct ]]; then
            printf '\033]133;D;%d\033\\' "$exit_code"
        fi
        if [[ -n $_terminal_last_command && -r $_terminal_history_helper ]] && (( $+commands[python3] )); then
            print -rn -- "$_terminal_last_command" |
                python3 -S "$_terminal_history_helper" record "$_terminal_last_directory" "$exit_code" >/dev/null 2>&1 || true
        fi
        _terminal_command_running=0
        _terminal_last_command=''
    fi
    if [[ $TERM == foot || $TERM == foot-direct ]]; then
        printf '\033]133;A\033\\'
    fi
    return 0
}

function _terminal_project_history {
    local -a events
    local selected
    events=("${(@Onk)history}")
    # Append a sentinel so command substitution preserves trailing newlines.
    if selected=$(
        if (( ${#events} )); then
            local event
            for event in "${events[@]:0:1500}"; do
                print -rN -- "${history[$event]}"
            done
        fi | python3 -S "$_terminal_history_helper" select "$PWD" "$BUFFER" &&
        print -rn -- .
    ); then
        BUFFER=${selected%.}
        CURSOR=${#BUFFER}
    fi
    zle reset-prompt
}

setopt HIST_IGNORE_SPACE
add-zsh-hook preexec _terminal_preexec
add-zsh-hook precmd _terminal_precmd
if [[ -r $_terminal_history_helper ]] && (( $+commands[python3] && $+commands[fzf] )); then
    zmodload zsh/parameter
    zle -N _terminal_project_history
    bindkey -M emacs '^R' _terminal_project_history
    bindkey -M viins '^R' _terminal_project_history
    bindkey -M vicmd '^R' _terminal_project_history
fi
