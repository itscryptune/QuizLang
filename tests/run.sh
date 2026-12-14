#!/usr/bin/env bash
set -eu
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd )
QUIZ="$ROOT/bin/quizlang"
TMP=$(mktemp -d)
trap 'rm -rf -- "$TMP"' EXIT
FILE="$TMP/input.quiz"

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
status() {
    local expected=$1 got=0
    shift
    bash "$QUIZ" "$@" > "$TMP/out" 2> "$TMP/err" || got=$?
    if [[ $got != "$expected" ]]; then
        cat "$TMP/out" "$TMP/err" >&2
        fail "expected status $expected, got $got: $*"
    fi
}

contains() { grep -Fq -- "$1" "$TMP/out" || fail "missing output: $1"; }
absent() { if grep -Fq -- "$1" "$TMP/out"; then fail "unexpected output: $1"; fi; }
fixture() { printf '%s\n' "$@" > "$FILE"; }
bad_source() {
    fixture "$@"
    status 1 --check "$FILE" </dev/null
    grep -Fq -- "$FILE:" "$TMP/err" || fail 'missing source location'
    absent 'Answer (' 
}

status 0 --version
contains 'QuizLang 1.0.0'
status 0 --help
contains 'Usage:'
status 0 --check "$ROOT/examples/linux.quiz" </dev/null
contains 'Syntax OK:'
absent 'Answer ('

printf '# comment\r\n quiz "C# basics"\r\nsay "literal #"' > "$FILE"
status 0 "$FILE"
contains 'C# basics'
contains 'literal #'
fixture 'quiz "Literal"' 'say "$HOME `echo not-run` $(echo not-run) 100%"'
status 0 "$FILE"
contains '$HOME `echo not-run` $(echo not-run) 100%'
bad_source 'quiz "unfinished'
bad_source 'quiz "title"extra'
bad_source 'quiz "title" # inline comments not supported'
bad_source 'quiz "title"' 'quiz "again"' 
bad_source 'say "missing title"'
bad_source '# comments only'
bad_source $'quiz "a\tb"'
printf 'quiz "a\0b"\n' >"$FILE"
status 1 --check "$FILE" 
grep -Fq 'NUL byte' "$TMP/err" || fail NUL
printf 'quiz "a\033b"\n' > "$FILE"
status 1 --check "$FILE"
grep -Fq 'Control character' "$TMP/err" || fail control 
status 1 "$TMP/missing.quiz"
status 1 "$TMP"

bad_source 'quiz "X"' 'question q choice "Q"' 'option "A" correct' 'end'
bad_source 'quiz "X"' 'question q choice "Q"' 'option "A"' 'option "B"' 'end'
bad_source 'quiz "X"' 'question q choice "Q"' 'option "A" correct' 'option "B" correct' 'end'
bad_source 'quiz "X"' 'question q choice "Q"' 'option "A" correct' 'option "A"' 'end'
bad_source 'quiz "X"' 'question q bool "Q"' 'answer maybe' 'end'
bad_source 'quiz "X"' 'question q bool "Q"' 'answer true' 'answer false' 'end'
bad_source 'quiz "X"' 'question q text "Q"' 'end'
bad_source 'quiz "X"' 'question q text "Q"' 'answer ""' 'end'
bad_source 'quiz "X"' 'question q text "Q"' 'answer ":quit"' 'end' 
bad_source 'quiz "X"' 'question q text "Q"' 'answer "A"' 'points 0' 'end'
bad_source 'quiz "X"' 'question q bool "Q"' 'answer true' 'points 101' 'end'
bad_source 'quiz "X"' 'question q bool "Q"' 'answer true' 'points 1' 'points 2' 'end'
bad_source 'quiz "X"' 'question q bool "Q"' 'answer true' 'hint "a"' 'hint "b"' 'end'
bad_source 'quiz "X"' 'question q bool "Q"' 'option "A" correct' 'end'
bad_source 'quiz "X"' 'question q bool "Q"' 'answer true'
bad_source 'quiz "X"' 'question q bool "Q"' 'answer true' 'end' 'question q bool "Again"'
bad_source 'quiz "X"' 'question 1bad bool "Q"'
bad_source 'quiz "X"' 'say "run"' 'question q bool "Q"' 'answer true' 'end'
bad_source 'quiz "X"' 'question q bool "Q"' 'answer true' 'end' 'ask q' 'ask missing'
status 1 "$FILE" </dev/null
absent 'Answer ('

status 0 "$ROOT/examples/linux.quiz" <<< $'x\n?\n?\n2\n PWD '
contains 'Invalid answer'
contains 'it has two letters.' 
contains '3/3 points (100%)'
contains 'Correct: 2/2 questions'

status 0 "$ROOT/examples/linux.quiz" <<< $'1\nwrong'
contains '0/3 points (0%)'
contains 'Answer: ls' 

status 0 "$ROOT/examples/linux.quiz" <<< $':skip\npwd'
contains 'Skipped.'
contains '1/3 points (33%)'

status 3 "$ROOT/examples/linux.quiz" <<< $'2\n:quit'
contains '2/2 points (100%)'
contains 'Correct: 1/1 questions'

status 3 "$ROOT/examples/linux.quiz" </dev/null
contains '0/0 points (N/A)'

status 0 "$ROOT/examples/general.quiz" <<< $'2\nmaybe\nT\n\n  HYPERTEXT MARKUP LANGUAGE '
contains 'Invalid answer' 
contains '4/4 points (100%)'

fixture 'quiz "Repeated"' 'question q bool "Q"' 'answer true' 'end' 'ask q' 'ask q' 'show asked'
status 0 "$FILE" <<< $'t\nf'
contains 'asked = 2' 
contains '1/2 points'

fixture 'quiz "Empty"'
status 0 "$FILE" </dev/null
contains '0/0 points (N/A)'

fixture 'quiz "Text"' 'question q text "Q"' 'answer "One"' 'answer "Two"' 'end' 'ask q'
status 0 "$FILE" <<< ' TWO '
contains '1/1 points' 