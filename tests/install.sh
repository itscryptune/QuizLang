#!/usr/bin/env bash
set -eu
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd )
TMP=$(mktemp -d)
trap 'rm -rf -- "$TMP"' EXIT

export HOME="$TMP/home with spaces"
mkdir -p "$HOME"
bash "$ROOT/install.sh" --local "$ROOT/bin/quizlang" >/dev/null
[[ $("$HOME/.local/bin/quizlang" --version) == 'QuizLang v1.0.1' ]]
(cd /tmp && PATH="$HOME/.local/bin:$PATH" quizlang --check "$ROOT/examples/adaptive.quiz")
bash "$ROOT/install.sh" --local "$ROOT/bin/quizlang" >/dev/null
export HOME="$TMP/conflict"
mkdir -p "$HOME/.local/bin"
printf 'keep me\n' > "$HOME/.local/bin/quizlang"
if bash "$ROOT/install.sh" --local "$ROOT/bin/quizlang" >/dev/null 2>&1; then exit 1; fi
[[ $(cat "$HOME/.local/bin/quizlang") == 'keep me' ]]

export HOME="$TMP/invalid"
mkdir -p "$HOME"
printf 'if then\n' > "$TMP/bad"
: > "$TMP/empty"
for file in "$TMP/bad" "$TMP/empty"; do
    if bash "$ROOT/install.sh" --local "$file" >/dev/null 2>&1; then exit 1; fi
    [[ ! -e $HOME/.local/bin/quizlang ]]
    [[ -z $(find "$HOME/.local/bin" -name '.quizlang.*' -print) ]]
done
printf 'Installer tests passed.\n'