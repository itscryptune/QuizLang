#!/usr/bin/env bash
source bin/quizlang
trap 'terminal_restore' EXIT
trap 'exit 130' INT
source_file=examples/linux.quiz
load_source && parse_program || exit 1
reset_session
terminal_setup || exit 1
draw_page question_view list 1 || exit
pause_screen || exit $?
draw_page question_view list 1 'Hint: it has two letters.' || exit 1
pause_screen