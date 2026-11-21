#!/bin/bash


# ask.sh - demo: use Inquirer.js from a bash script to ask for one string.
#
# First run installs @inquirer/prompts into ./.inquirer next to this script
# (needs node and npm). Later runs reuse it. The prompt is drawn on stderr
# and the answer is printed on stdout, so bash can capture it with $(...).
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB="$DIR/.inquirer"
# v7 supports Node >= 18. Newer majors need a newer Node (v8 wants 22.22+).
INQUIRER_VERSION="${INQUIRER_VERSION:-7}"

command -v node >/dev/null || { echo "node is required (try: nvm install --lts)" >&2; exit 1; }
command -v npm  >/dev/null || { echo "npm is required" >&2; exit 1; }
[ -t 0 ] || { echo "ask.sh needs an interactive terminal" >&2; exit 1; }

# --- bootstrap: install Inquirer once ---------------------------------
if [ ! -d "$LIB/node_modules/@inquirer/prompts" ]; then
    echo "Installing @inquirer/prompts@$INQUIRER_VERSION ..." >&2
    mkdir -p "$LIB"
    printf '{ "name": "ask-demo", "private": true, "type": "module" }\n' > "$LIB/package.json"
    npm install --prefix "$LIB" --silent --no-audit --no-fund \
        "@inquirer/prompts@$INQUIRER_VERSION" >&2
fi

# --- the Node side: one prompt, answer to stdout ------------------------
cat > "$LIB/ask.mjs" <<'JS'
import { input } from '@inquirer/prompts';

const answer = await input(
  {
    message: process.argv[2] ?? 'Enter a value:',
    default: process.argv[3],
    validate: (v) => v.trim().length > 0 || 'Please enter something.',
  },
  { output: process.stderr }, // keep stdout clean for the answer
);

process.stdout.write(answer.trim());
JS

# --- use it from bash ----------------------------------------------------
# Ctrl+C makes the Node process exit non-zero, which `set -e` turns into a
# clean stop here.
name="$(node "$LIB/ask.mjs" "What is your project name?" "my-project")"

echo "You entered: $name"

#function choose_from_menu() {
#    local -r prompt="$1" outvar="$2" options=("${@:3}")
#    local cur=0 count=${#options[@]} index=0
#    local esc=$(echo -en "\e") # cache ESC as test doesn't allow esc codes
#    printf "$prompt\n"
#    while true
#    do
#        # list all options (option list is zero-based)
#        index=0 
#        for o in "${options[@]}"
#        do
#            if [ "$index" == "$cur" ]
#            then echo -e " >\e[7m$o\e[0m" # mark & highlight the current option
#            else echo "  $o"
#            fi
#            (( ++index ))
#        done
#        read -s -n3 key # wait for user to key in arrows or ENTER
#        if [[ $key == $esc[A ]] # up arrow
#        then (( cur-- )); (( cur < 0 )) && (( cur = 0 ))
#        elif [[ $key == $esc[B ]] # down arrow
#        then (( ++cur )); (( cur >= count )) && (( cur = count - 1 ))
#        elif [[ $key == "" ]] # nothing, i.e the read delimiter - ENTER
#        then break
#        fi
#        echo -en "\e[${count}A" # go up to the beginning to re-render
#    done
#    # export the selection to the requested output variable
#    printf -v $outvar "${options[$cur]}"
#}#

#selections=(
#"Wordpress Single Site"
#"Wordpress MultiSite"
#"Laravel Stub"
#"NextJS"
#)#

#choose_from_menu "What do we want to build today?" selected_choice "${selections[@]}"
#echo "Selected choice: $selected_choice"#
#

#if [ ! -d "$LIB/node_modules/@inquirer/prompts" ]; then
#    echo "Installing @inquirer/prompts@$INQUIRER_VERSION ..." >&2
#    mkdir -p "$LIB"
#    printf '{ "name": "ask-demo", "private": true, "type": "module" }\n' > "$LIB/package.json"
#    npm install --prefix "$LIB" --silent --no-audit --no-fund \
#        "@inquirer/prompts@$INQUIRER_VERSION" >&2
#fi#

#name="$(node "$LIB/projectname.js" "What is your project name?" "my-project")"
# 
#echo "You entered: $name"