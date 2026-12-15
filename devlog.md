# QuizLang
## Devlog

**Each Quotes below represent the work for one commit.**

> Set up the workspace. initialized git and created gitignore and gitattribute files. 

> I added the source reader with original line numbers and whole line comments. Kept # inside strings and accounted for windows line endings.

> I compared read -a with the tokenizer that preserves quoted strings. Added token forms so later grammer checks can distinguish a word form a string.

> I added a question registry and separate istruction list. The parser checks choice questions and unknown question IDs before any player input.

> I connected the validated instruction list to the choice runner. Scoring is updated once for each valid answer; EOF stops without counting the unfinished question.

> I extended the same registory and answer to support Boolean and short-text questions. Added a mixed quiz to exercise all three question types.

> I added the points, hints, explanation and skipping. I reused the integer parser to validate the point values. Partial results exclude unfinished questions. 

> I added bounded integer operands and session variables. Built-in counters remain read-only, say and show now work alongside ask.

> I added a block stack and jump table. Tested a nested branch and structural errors. Unknown variables are resolved only when an instruction runs.

> I added a example git quiz with two learning paths and a streak. the linux example now uses a score condition

> I added help, version and syntax-only validation. Feedback has optional terminal colors while redirected output stays plain. 

> I added opt-in reports for complete and partial sessions. Reports omit typed answers and refuse existing files. Also added check-only mode which never writes one.

> I added isolated parser fixtures and scripted answer sequences for the three question types. Tests check output and exit statuses rather than relying on visual inspection.

> I expanded the regression tests to cover nested branches, integer boundaries, malformed input, command line errors and report handling. 

> I added local and tagged remote installation paths. Local checks use isolated homes and protect existing commands. Remote installation is still pending the real release. Also made sure that `QuizLang v1.0.0` stays consistent in all files. 

> I added small terminal formatting helpers and a startup header showing the source and question definitions. Kept the existing colour fallback.

> I added numbered question headers, a live score and a separate line for response controls. I updated the feedback labels and the tests that checks them.

> I added a score bar and a dedicated completion and early exit screen. I retained the existing text report totals and kept the intermediate show score insturctions useful.

> I explored redrawing the terminal and added helpers to save and restore input settings. Added a key reader that consumes common arrow escape sequence. The quiz runner is not connected to the new input yet.

> The answer editor was in place, but the scratch prompt was not accepting my typing in Git Bash. I decided to use Bash's single character read instead of setting nancanonical mode for whole session. Kept the existing answer buffer and terminal cleanup.

> I added a page renderer that checks terminal dimensions. kept the question header and menu separate from scoring and reused the tested answer editor.

> I separated score updates from display then connected the fixed question and review pages. Program messages and score snapshots get thier own page. The final summary is drawn once. The terminal mode is restored before reports are written.

> I checked the terminal input and cleanup paths and replaced the Linux example with the five definition adaptive quiz. Updated score and report tests to use the current demo rather than retaining old example.

> I added regression checks for the final score bar, selected branches, output without spaces and filtered keyboard input. 

> The heading was out of view and earlier shell content was being accessible mid quiz. I added an alternate screen and moved the results and runtime diagnostics back to the normal terminal.

> I separated page measurement from drawing. Added manual resize and retry without restarting the current question or changing the score. 

> I added startup size estimation and an optional `mintyy` launcher. Without mintty the current terminal can still be resided manually. New windows are only offered before play, avoiding loss of an active session, and only in case the terminal size is small.

> I recorded definition order separately and expanded `ask_all` and grouped ask into ordinary instructions leaving the runtime and scoring unchanged. 

> I simplified the public examples and added grammar and laucher detection regression checks.

> I added a language reference `docs/language.md`

> I created the `README.md`

> I updated language reference `docs/language.md` to include variables, builtin variables, limits, keyboard controls etc.

> I found a bug when resizing the mintty window the screen goes blank. I added a resize aware keyboard loop and kept track of current page so it could be redrawn without resetting the question or typed answer. 

> I updated the `README.md` to include screenshots.

> I added a QuizLang icon for the mintty window instead of the default icon. I made the design in canva exported as png and convert it into a ico file form online convertor. If the icon is missing it falls back to default icon. I tried to keep the icon `assets\quizlang.ico` quite simple but nice

> I thought why the window view only when terminal size is small. I added a flag `--window` which open the mintty window but i found that mintty only comes in window wsl and git bash not linux so it will go to fallback. 

> I updated the `README.md` to update screenshots with logos.

> I updated the language reference `docs/language.md`

> I am preparing the first release v1.0.0 on Github.

> I updated the `README.md` to fix the logo alignment

> I updated the language reference `docs/language.md` to fix the logo alignment.

> I decided to commit the .scratch/ folder and files i used for small experiments and other during development and kept it out of git till now. commiting them to github for reference.

> While submitting and testing in the bashed vm, I realized I hadn't given the executable permissions of the scripts before committing. Since I'm developing on Windows using Git Bash, I updated the permissions in Git so Linux users can execute the scripts directly.

> I am preparing the v1.0.1 patch release on Github.