#!/usr/bin/env bash
source bin/quizlang
trap 'terminal_restore' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP
terminal_setup || exit 1

read -r rows screen_cols < <(stty size)
if [[ ! $screen_cols =~ ^[0-9]+$ ]] || (( screen_cols < 48 )); then
    printf 'Widen the terminal before testing.\n' >&2; exit 1
fi
input_locale=${LC_ALL:-${LC_CTYPE:-${LANG:-C}}}
read_fixed_answer || exit $?
printf 'Received: %s\n' "$typed_answer"
pause_screen