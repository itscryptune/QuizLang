#!/usr/bin/env bash
source bin/quizlang
source_file=examples/linux.quiz

load_source && parse_program || exit 1
for response in 2 1 9 08 '1+1' x; do
    grade_answer list "$response"
    printf '%s => %s\n' "$response" "$?"
done