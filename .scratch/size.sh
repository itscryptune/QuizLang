#!/usr/bin/env
source bin/quizlang
source_file=examples/linux.quiz
load_source && parse_program || exit 1
reset_session
fixed_screen=1
startup_rows 48 && printf '48 columns: %s rows\n' "$startup_required"
startup_rows 80 && printf '80 columns: %s rows\n' "$startup_required"