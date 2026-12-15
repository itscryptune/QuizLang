#!/usr/bin/env bash
set -eu

REPO='itscryptune/QuizLang' 
TAG='v1.0.1'

if (( $# == 0 )); then
    mode=remote
elif [[ $# == 2 && $1 == --local ]]; then
    mode=local
    source_file=$2
else
    printf 'Usage: bash install.sh [--local path/to/quizlang]\n' >&2
    exit 2
fi
bin_dir="$HOME/.local/bin"
target="$bin_dir/quizlang"
mkdir -p -- "$bin_dir"
temp=$(mktemp "$bin_dir/.quizlang.XXXXXX")
trap 'rm -f -- "$temp"' EXIT

if [[ $mode == local ]]; then
    cp -- "$source_file" "$temp"
else
    curl --fail --silent --show-error --location --proto '=https' \
    --proto-redir '=https' --connect-timeout 5 --max-time 30 \
    --output "$temp" "https://raw.githubusercontent.com/$REPO/$TAG/bin/quizlang"
fi

if [[ ! -s $temp ]] || ! bash -n "$temp"; then
    printf 'Invalid or empty Bash script\n' >&2
    exit 1
fi
if [[ $(bash "$temp" --version) != 'QuizLang v1.0.1' ]]; then
    printf 'Unexpected QuizLang version\n' >&2
    exit 1
fi
chmod 755 "$temp"
if [[ -e $target || -L $target ]]; then
    if [[ -f $target && ! -L $target && -x $target ]] && cmp -s -- "$temp" "$target"; then
        printf 'QuizLang already installed at %s\n' "$target"
        exit 0
    fi
    printf 'Refusing to replace %s\n' "$target" >&2
    exit 1
fi
ln -T -- "$temp" "$target"
printf 'Installed %s\n' "$target"

case ":$PATH:" in
    *":$bin_dir:"*) ;;
    *) printf 'Add ~/.local/bin to PATH if needed.\n' ;;
esac