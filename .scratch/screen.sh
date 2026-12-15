#!/usr/bin/env bash
printf 'First screen\n'
IFS= read -r -p 'Press Enter to redraw: ' unused
printf '\033[2J\033[H'
printf 'Second screen\n' 
IFS= read -r -p 'Press Enter to finish: ' unused