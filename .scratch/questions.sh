#!/usr/bin/env bash
source bin/quizlang
source_file='<scratch>' line_no=1
reset_parser
tokenize 'question list choice "Which command lists files?"' && begin_question
tokenize 'option "cd"' && parse_field
tokenize 'option "ls" correct' && parse_field
tokenize 'end' && parse_field
declare -p q_type q_count q_correct q_items