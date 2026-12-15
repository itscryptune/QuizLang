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
    absent 'Answer:' 
}

status 0 --version
contains 'QuizLang v1.0.0'
status 0 --help
contains 'Usage:'
status 0 --check "$ROOT/examples/linux.quiz" </dev/null
contains 'Syntax OK:'
absent 'Answer:'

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

#Test invalid question definitions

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
absent 'Answer:'

# Test scoring and interaction 

status 0 "$ROOT/examples/linux.quiz" <<< $'x\n?\n?\n2\n MKDIR \nt\nchmod'
contains 'Invalid answer'
contains 'it has two letters.' 
contains '6/6 points (100%)'
contains 'Correct: 4/4 questions'

status 0 "$ROOT/examples/linux.quiz" <<< $'1\nwrong\nf\nf'
contains '0/5 points (0%)'
contains 'Correct answer: ls' 

status 0 "$ROOT/examples/linux.quiz" <<< $':skip\nmkdir\nt\nchmod'
contains 'Skipped.'
contains '5/6 points (83%)'

status 3 "$ROOT/examples/linux.quiz" <<< $'2\n:quit'
contains '1/1 points (100%)'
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

# Testing branching and numeric boundaries

status 0 "$ROOT/examples/adaptive.quiz" <<< $'2\ngit commit'
contains 'Moving to a harder question.'
contains '3/3 points'
absent "Let's practice the basics"

status 0 "$ROOT/examples/adaptive.quiz" <<< $'1\nf'
contains "Let's practice the basics"
contains '1/2 points'
absent 'Moving to a harder question.'

status 0 "$ROOT/examples/variable.quiz" <<< $'t\nf'
contains 'streak = 2'
status 0 "$ROOT/examples/variable.quiz" <<< $'t\nt'
contains 'streak = 0'

fixture 'quiz "Nested"' 'let n -08' 'add n +002' 'if n < 0' 'if n == -6' 'say "inner"' \
'else' 'show missing' 'end' 'else' 'show missing' 'end' 'show n'
status 0 "$FILE"
contains 'inner'
contains 'n = -6' 
bad_source 'quiz "X"' 'else'
bad_source 'quiz "X"' 'end'
bad_source 'quiz "X"' 'if 1 == 1' 
bad_source 'quiz "X"' 'if 1 == 1' 'else' 'else' 'end'
bad_source 'quiz "X"' 'if 1 = 1' 'end'
bad_source 'quiz "X"' 'let n 1000001'
bad_source 'quiz "X"' 'let n 1+1'
for instruction in 'set missing 1' 'let score 1' 'let n missing' 'show missing'; do
    fixture 'quiz "X"' "$instruction"
    status 0 --check "$FILE"
    status 1 "$FILE"
done

fixture 'quiz "X"' 'let n 1000000' 'add n 1'
status 1 "$FILE"
grep -Fq 'Variable out of range' "$TMP/err" || fail range
fixture 'quiz "X"' 'let n 0' 'let n 1'
status 1 "$FILE"

# Check limits and command line arguments

{
    printf 'quiz "Deep"\n'
    for ((i=0; i<17; i++)); do printf 'if 1 == 1\n'; done
    for ((i=0; i<17; i++)); do printf 'end\n'; done
} > "$FILE"
status 1 --check "$FILE"
grep -Fq 'nesting limit' "$TMP/err" || fail depth

{
    printf 'quiz "Many"\n'
    for ((i=0; i<1001; i++)); do printf 'say "x"\n'; done
} > "$FILE"
status 1 --check "$FILE"
grep -Fq 'Too many instructions' "$TMP/err" || fail instructions

{
    printf 'quiz "Many"\n'
    for ((i=0; i<5000; i++)); do printf '# comment\n'; done
} > "$FILE"
status 1 --check "$FILE"
grep -Fq 'Source limit' "$TMP/err" || fail lines
printf 'quiz "Line limit"\n#%4095s\n' "" > "$FILE"
status 0 --check "$FILE" 
printf 'quiz "Line limit"\n#%4096s\n' "" > "$FILE"
status 1 --check "$FILE" 
grep -Fq 'Source limit' "$TMP/err" || fail line-length
status 2
status 2 --bad
status 2 --check --help
status 2 --version "$FILE"
status 2 --report
status 2 "$FILE" --check
status 2 "$FILE" "$FILE"

fixture 'quiz "File path"' 
cp "$FILE" "$TMP/with spaces.quiz"
status 0 --check "$TMP/with spaces.quiz"
cp "$FILE" "$TMP/-quiz"
(cd "$TMP" && status 0 --check -- -quiz)

# Test reports and plain output

REPORT="$TMP/quiz report.txt"
status 0 --no-color --report "$REPORT" "$ROOT/examples/linux.quiz" <<< $'2\nmkdir\nt\nchmod'
contains '6/6 points' 
grep -Fq 'Session: complete' "$REPORT" || fail report
grep -Fq 'files: correct (1/1 points)' "$REPORT" || fail report-row
if grep -q $'\033' "$TMP/out" "$REPORT"; then fail colour; fi
cp "$REPORT" "$TMP/original"
status 1 --report "$REPORT" "$ROOT/examples/linux.quiz" </dev/null
cmp -s "$REPORT" "$TMP/original" || fail overwritten
status 3 --report "$TMP/partial" "$ROOT/examples/linux.quiz" <<< $'2\n:quit'
grep -Fq 'Session: partial' "$TMP/partial" || fail partial
grep -Fq '1/1 points' "$TMP/partial" || fail partial-score
if grep -Fq 'directory:' "$TMP/partial"; then fail unfinished; fi
status 2 --check --report "$TMP/not-written" "$ROOT/examples/linux.quiz" 
[[ ! -e $TMP/not-written ]] || fail check-wrote-report
status 1 --report "$TMP/missing-dir/report" "$ROOT/examples/linux.quiz" <<< $'2\nmkdir\nt\nchmod'

for file in "$ROOT"/examples/*.quiz; do
    status 0 --check "$file" </dev/null
done

# Final output and key handling
status 0 --no-color "$ROOT/examples/linux.quiz" <<< $'2\nmkdir\nt\nchmod'
contains 'QuizLang_'
contains 'Questions defined: 5'
contains 'QUESTION 04 - 2 POINTS'
contains 'Score: 4/4'
contains 'Result: 6/6 points (100%)'
contains '[####################]'
contains 'Questions answered: 4'
contains 'QUIZ COMPLETE'
absent 'QUESTION 05'
absent 'The cd command changes directory'
absent 'Press Enter to continue'
[[ $(grep -c '^Result:' "$TMP/out") == 1 ]] || fail duplicate-summary
if grep -q $'\033' "$TMP/out"; then fail escape; fi

status 0 --no-color "$ROOT/examples/linux.quiz" <<< $'1\nwrong\nf\nt'
contains 'Result: 1/5 points (20%)'
contains '[####----------------]'
contains 'Incorrect: 3'
absent 'Which command changes file permissions?'
status 3 "$ROOT/examples/linux.quiz" <<< $':skip\n:quit'
contains 'SESSION ENDED EARLY'
contains 'Questions answered: 0'
contains 'Skipped: 1'
contains 'Result: 0/1 points (0%)'
absent 'QUIZ COMPLETE'
status 3 "$ROOT/examples/linux.quiz" </dev/null
contains 'Result: 0/0 points (N/A)'
contains '[--------------------]'

fixture 'quiz "Bar check"' 'question q bool "Bash supports functions."' \
    'answer true' 'points 4' 'end' 'question r bool "Bash is a browser."' \
    'answer false' 'end' 'ask q' 'show score' 'ask r' 'show score'
status 0 "$FILE" <<< $'t\nt'
contains 'Result: 4/4 points (100%)'
contains 'Result: 4/5 points (80%)'
contains '[################----]'
[[ $(grep -c '^Result:' "$TMP/out") == 2 ]] || fail snapshots
fixture 'quiz "Repeated"' 'question q bool "Bash supports functions."' \
    'answer true' 'end' 'ask q' 'ask q'
status 0 "$FILE" <<< $'t\nf'
contains 'QUESTION 02 - 1 POINT'
contains 'Questions answered: 2'

fixture 'quiz "Error display"' '# comment' 'ask missing'
status 1 --check "$FILE"
grep -Fq -- "$FILE:3: Unknown question: missing" "$TMP/err" || fail location
grep -Fq -- '> 3 | ask missing' "$TMP/err" || fail source-excerpt
absent 'Answer:'
absent 'QuizLang_'
status 1 "$FILE" </dev/null
absent 'Answer:'
fixture 'quiz "Runtime error"' 'show missing'
status 1 "$FILE"
grep -Fq -- '> 2 | show missing' "$TMP/err" || fail runtime-excerpt
absent 'QUIZ COMPLETE'
status 0 --check "$ROOT/examples/linux.quiz"
contains 'Syntax OK:'
absent 'QuizLang_'
absent 'Answer:'

# Arrow escape sequences, Tab and Backspace
(
    source "$QUIZ"
    screen_cols=80
    input_locale=C
    read_fixed_answer > "$TMP/key-output" || fail input
    [[ $typed_answer == ls ]] || fail key-filter
    read_fixed_answer > "$TMP/key-output" || fail text-input
    [[ $typed_answer == "git commit" ]] || fail space-input
    read_fixed_answer > "$TMP/key-output" || fail command-input
    [[ $typed_answer == :quit ]] || fail command-text
) < <(printf 'lX\177\033[A\033[B\033[C\033[D\ts\ngit commit\n:quit\n')

# ask_all and laucher detection 

fixture 'quiz "Ordered"' 'question z bool "First definition"' \
    'answer true' 'points 2' 'end' 'question a bool "Second definition"' \
    'answer false' 'end' 'ask_all'
status 0 "$FILE" <<< $'t\nf'
contains 'Result: 3/3 points (100%)'
contains 'Questions answered: 2'

fixture 'quiz "Grouped"' 'question z bool "First"' 'answer true' 'end' \
    'question a bool "Second"' 'answer false' 'end' \
    'if 0 == 1' 'ask_all' 'else' 'ask a z a' 'end'
status 0 "$FILE" <<< $'f\nt\nf'
contains 'Result: 3/3 points (100%)'
contains 'Questions answered: 3'

fixture 'quiz "Invalid group"' 'question q bool "Ready?"' \
    'answer true' 'end' 'ask q missing'
status 1 --check "$FILE"
grep -Fq 'Unknown question: missing' "$TMP/err" || fail group-validation
absent 'Answer:'
bad_source 'quiz "Empty"' 'ask_all'
bad_source 'quiz "Arguments"' 'ask_all q'
bad_source 'quiz "Missing ID"' 'ask'
bad_source 'quiz "Quoted ID"' 'ask "q"'

{
    printf '%s\n' 'quiz "Limit"' 'question q bool "Ready?"' 'answer true' 'end'
    for ((i=0; i<500; i++)); do printf 'ask q q\n'; done
} > "$FILE"
status 0 --check "$FILE"
printf 'ask q\n' >> "$FILE"
status 1 --check "$FILE"
grep -Fq 'Too many instructions' "$TMP/err" || fail exapanded-limit

(
    source "$QUIZ"
    QUIZLANG_NEW_WINDOW=1
    if can_launch; then fail lauch-recursion; fi
    unset QUIZLANG_NEW_WINDOW
    PATH=
    if can_launch; then fail missing-launcher; fi
)
status 0 --no-color "$ROOT/examples/linux.quiz" <<< $'2\nmkdir\nt\nchmod'
if grep -q $'\033' "$TMP/out"; then fail excape; fi

printf 'QuizLang tests passed.\n'