#!/usr/bin/env bash

source bin/quizlang
source_file='<scratch>' line_no=1
for line in 'question list choice "Which command lists files?"' 'say "C# $HOME"' 'say ""' 'say \ 
"unfinished' 'say "a"b'; do
    if tokenize "$line"; then
        printf '%s\m' "$form"
        printf '<%s>\n' "${tok[@]}"
    fi
done