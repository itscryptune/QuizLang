#!/usr/bin/env bash

conflict=$(mktemp -d "$PWD/.scratch/conflict.XXXXXX")
mkdir -p "$conflict/.local/bin"
printf 'keep the file\n' > "$conflict/.local/bin/quizlang"
HOME="$conflict" bash install.sh --local bin/quizlang
echo "status=$?"
cat "$conflict/.local/bin/quizlang"
invalid=$(mktemp -d "$PWD/.scratch/invalid.XXXXXX")
HOME="$invalid" bash install.sh --local .scratch/bad-script
echo "status=$?"
ls -a "$invalid/.local/bin"