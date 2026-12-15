#!/usr/bin/env bash
source bin/quizlang

for input in 08 -08 +002 0 -0 1000000 1000001 '1+1' 'x[0]'; do
    if parse_integer "$input"; then
        printf '%s -> %s\n' "$input" "$number"
    else
        printf '%s -> invalid\n' "$input" 
    fi
done