#!/usr/bin/env bash

line='question list choice "Which command list files?"'
read -r -a words <<< "$line"
printf '<%s>\n' "${words[@]}"