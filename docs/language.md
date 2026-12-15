<h1>
    <img src="../assets/quizlang.ico" width="48" align="absmiddle" alt="QuizLang logo">
    Quizlang language reference
</h1>

QuizLang uses `.quiz` files to define and run quizzes.

## Basic Rule

- Every quiz starts with `quiz "Title"`
- Write one instruction per line
- Define questions before asking them
- Indentation is optional
- Empty lines are ignored
- Lines starting with `#` are comments
- Keywords and question IDs are case-sensitive
- Question IDs can contain letters, numbers and underscores
- IDs must start with a letter or underscore
- Strings use double quotes
- Escape sequences and inline comments are not supported

## Question Types

### Multiple Choice

```quiz
question q1 choice "Which command lists files?"
    option "cd"
    option "ls" correct
    option "pwd"
end
```

- A question can have 2 to 9 options
- Only one option can be correct
- Options must be unique
- Enter the option number to answer

### True or False

```quiz
question q2 bool "Bash supports functions."
    answer true
end
```

- Use `answer true` or `answer false`
- only takes `true`, `false`, `t` or `f` as input
- Answers are case insensitive

### Short Text

```quiz
question q3 text "Which command creates a directory?"
    answer "mkdir"
end
```

- A question can have up to 20 accepted answers
- Answers are case insensitive
- Spaces at the beginning and end are ignored

## Optional Question Fields

```quiz
question q1 text "Which command prints the current directory?"
    answer "pwd"
    hint "Print working directory."
    explain "pwd displays the current working directory."
    points 2
end
```
- `hint "Text"` - Adds a hint
- `explain "Text"` - Shows an explanation after answering
- `points N` - Sets how many points the question is worth
- Each of these fields can be used once per question
- Points can range from 1 to 100
- Every question is worth 1 point by default.

## Asking Questions

Ask a single question:
```quiz
ask q1
```

Ask Multiple questions in order:
```quiz
ask q1 q2 q3
```

Ask all defined questions in their original order:
```quiz
ask_all
```

- Questions can be asked more than once
- `ask_all` takes no arguments
- Questions are not asked automatically

## Variables

Variables store integer values during a quiz.
```quiz
let streak 0
add streak 1
set streak 0
show streak
```

- `let` creates a variable
- `set` changes an existing variable
- `add` adds a value to a variable
- `show` displays its value
- Values can range from -1000000 to 1000000
- Negative numbers and leading zeros are supported
- Mathematical expressions are not supported

## Built-in Variables

These variables are managed automatically by QuizLang.

| Variable | Meaning |
| --- | --- |
| `score` | Points earned |
| `possible` | Total points available so far |
| `asked` | Answered and skipped questions |
| `correct` | Correct Answers |
| `wrong` | Incorrect Answers |
| `skipped` | Skipped questions |
| `last_correct` | 1 if correct, otherwise 0 |

Built-in variables cannot be changed using `let`, `set` or `add`

## Conditions

Conditions let you change the quiz depending on the user's answers
```quiz
ask begineer

if last_correct == 1
    ask advanced
else
    ask practice
end
```

Supported comparison operators:

- `==` Equal to
- `!=` Not equal to 
- `>` Greater than
- `<` Less than
- `>=` Greater than or equal to 
- `<=` Less than or equal to

Conditions can compare numbers and variables/

- `else` is optional
- Conditions must end with `end`
- Conditions can be nested up to 16 levels
- Loops and Bash command execution are not supported

## Message and Results
```quiz
say "Good job!"
show score
show streak
```

- `say` displays a message
- `show score` displays the current results.
- `show NAME` displays a variable
- Final results are displayed automatically
- You do not need to add `show score` at the end

## Scoring

- Correct answers earn the question's points
- Incorrect and skipped answers earn zero points
- Hints do not reduce the score
- Unfinished questions are not counted
- The score percentage is rounded down
- If there are no available points, the percentage is N/A

## Keyboard Controls

| Input | Action |
| --- | --- |
| Enter | Submit an answer or continue |
| Backspace | Delete the last character |
| `?` | Show a hint |
| `:skip` | Skip the current question |
| `:quit` | End the quiz |
| Ctrl+C | Interrupt QuizLang |
| Ctrl+D | End input |

Arrow keys and Tab are ignored <br>
Each question replaces the previous screen in an interactive terminal

## Terminal Size

If the quiz does not fit in your terminal:

- Enlarge the terminal and enter `:retry`
- Enter `:quit` to exit
- Enter `:start` to open a larger terminal before starting

`:start` is only available when `mintyy` is supported and available <br>
If `mintyy` is unavailable, resize the current terminal manually

## CLI Commands

Run a quiz:
```bash
quizlang examples/linux.quiz
```
Check a quiz without playing
```bash
quizlang --check examples/linux.quiz
```
Run without colours:
```bash
quizlang --no-color examples/linux.quiz
```
Open in separate Mintty window:
```bash
quizlang --window examples/linux.quiz
```
Save the results:
```bash
quizlang --report result.txt examples/linux.quiz
```
Other options
```bash
quizlang --help
quizlang --version
```

- Options must come before the quiz filename
- `--` ends option parsing
- Reports do not include typed answers.
- Existing report files are not overwritten
- Reports cannot be used with `--check`
- Reports are not saved on runtime errors.
- `--window` requires `Mintty` which comes with Git Bash in windows
- `--window` cannot be used with `--check` 

## Limits

| Item | Limit |
| --- | --- |
| Source lines | 5000 |
| Bytes per line | 4096 |
| Question definitions | 200 |
| Executable instructions | 1000 |
| Options per question | 9 |
| Accepted text answers | 20 |
| Points per question | 100 |
| Nested conditions | 16 |

Grouped asks and `ask_all` count towards the instruction limit after expansion

## Exit Codes

| Code | Meaning |
| :---: | --- |
| 0 | Completed successfully |
| 1 | File, syntax, runtime or report error |
| 2 | Invalid CLI arguments |
| 3 | Quiz ended early |
| 130 | Interrupt using Ctrl+C |

## Requirements

- Bash 4.3 or newer
- An ANSI-compatible terminal and `stty` for fixed-screen mode
- GNU command-line utilities for installation
- curl for remote installation
- `Mintty` is optional