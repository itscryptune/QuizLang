<!-- <h1>
  <img src="assets\quizlang.ico" width="48" align="absmiddle" alt="QuizLang logo">
  QuizLang
</h1> -->
<h1 align="center">
  <img src="assets\quizlang.ico" width="100" alt="QuizLang logo">
  <br>
  QuizLang
</h1>
<p align="center">
  A tiny language for terminal quizzes.
</p>
<br>

QuizLang is tiny scripting language written in Bash for making terminal quizzes. You can write questions in a `.quiz` file and run them directly in your terminal.

It supports different question types, hints, scoring, variables and conditional questions without having to write a separate Bash script for every quiz.

## Installation

You will need Bash 4.3+ and GNU command-line utilities. You can use Linux, WSL or Git Bash on Windows.

Download or clone the repository, open a terminal in the project folder and run:
```bash
bash install.sh --local bin/quizlang
```
The installer puts QuizLang in `~/.local/bin`. If the command is not found, run:
```bash
export PATH="$HOME/.local/bin:$PATH"
```
Check the installation:
```bash
quizlang --version
```
You can also run QuizLang without installing it:
```bash 
bash bin/quizlang --help
```

## Screenshots

<table>
    <tr>
        <td align ="center">Start Page</td>
        <td align ="center">Hint</td>
    </tr>
    <tr>
        <td><img src ="assets\home.png" width="450"></td>
        <td><img src ="assets\hint.png" width="450"></td>
    </tr>
    <tr>
        <td align ="center">Correct</td>
        <td align ="center">Incorrect</td>
    </tr>
    <tr>
        <td><img src ="assets\correct.png" width="450"></td>
        <td><img src ="assets\incorrect.png" width="450"></td>
    </tr>
       <tr>
        <td align ="center">Invalid Response</td>
        <td align ="center">Report</td>
    </tr>
    <tr>
        <td><img src ="assets\invalid.png" width="450"></td>
        <td><img src ="assets\report.png" width="450"></td>
    </tr>
</table>
        

## Usage

Run an example quiz:
```bash 
quizlang examples/linux.quiz
```
Check quiz for syntax errors:
```bash
quizlang --check examples/linux.quiz
```
Run without colours:
```bash 
quizlang --no-color examples/linux.quiz
```
Save your quiz results:
```bash
quizlang --report result.txt examples/linux.quiz
```
Open in separate Mintty window:
```bash
quizlang --window examples/linux.quiz
```
The `--window` option requires `Mintty`, which comes with `Git Bash` in windows

## Creating a Quiz

Create a file called `example.quiz` and add the following:
```quiz
quiz "Bash basics"

question q1 choice "Which command lists files?"
    option "cd"
    option "ls" correct
    option "pwd"
    hint "it has two letters."
end

question q2 bool "Bash supports functions."
    answer true
end

ask_all
```

Run it using:
```bash
quizlang example.quiz
```

## Documentation

Read the [Language Reference](docs/language.md) to learn more about the syntax, variables, conditions and other available instructions.

You can also find some example quizzes in `examples/` folder.
