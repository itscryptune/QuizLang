#!/usr/bin/env bash
source bin/quizlang
reset_session
compare_values -2 '<' 0 && echo "$condition"
compare_values 2 '==' 0 && echo "$condition"