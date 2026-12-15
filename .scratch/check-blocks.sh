#!/usr/bin/env bash
source bin/quizlang
source_file=.scratch/nested.quiz
load_source && parse_program && declare -p ops jumps