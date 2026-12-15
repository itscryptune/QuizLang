#!/usr/bin/env bash
source bin/quizlang
source_file='<scratch>' line_no=1
reset_session
change_variable let bonus 08
change_variable add bonus -2
change_variable let copy bonus
change_variable set bonus 0
resolve_operand copy && echo "$number"
resolve_operand bonus && echo "$number"
change_variable set score 2; echo "status=?"
change_variable set missing 1; echo "status=$?"