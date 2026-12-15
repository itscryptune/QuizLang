#!/usr/bin/env bash
source bin/quizlang
LC_ALL=C
source_file=examples/general.quiz
load_source && parse_program && declare -p q_type q_count q_items