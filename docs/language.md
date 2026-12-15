# Quizlang language reference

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

## Requirements

- Bash 4.3 or newer
- An ANSI-compatible terminal and `stty` for fixed-screen mode
- GNU command-line utilities for installation
- curl for remote installation
- `Mintty` is optional