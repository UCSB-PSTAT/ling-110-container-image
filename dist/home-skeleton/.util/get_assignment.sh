#!/bin/bash
# Clone assignment repo
echo ""

# Don't go on if GitHub is not linked
if ! gh auth status >/dev/null 2>&1 || [ -z $gitname ]; then
    echo "Error: your GitHub account is not linked!"
    echo "Please run link_github"
    echo ""
    echo "If errors persist, contact the instructor"
    exit 1
fi

# Handling of invalid assignment code
if [ -z "$1" ]; then
    # No code provided
    echo "Error: you did not provide an assignment number"
    echo "The command should look like: get_assignment 1"
    echo ""
    exit 1
elif ! [[ "$1" =~ ^[0-9]+$ ]]; then
    echo "Error: $1 is not a valid assignment number"
    echo "The command should look like: get_assignment 1"
    echo ""
    exit 1
elif [ -d "$HOME/assignments/assignment$1" ]; then
    echo "Error: you have already retrieved assignment $1"
    echo ""
    exit 1
fi

# Don't go on if assignment does not exist
if [[ "$(curl -s "https://ucsb-ling110.github.io/classroom50/$classname/assignments.json" | jq "any(.assignments[]; .slug == \"assignment$1\")")" == "false" ]]; then
    echo "Error: assignment $1 is not recognized"
    echo "Please check the assignment number and try again"
    echo ""
    echo "If errors persist, contact the instructor"
    echo ""
    exit 1
fi

# Don't go on if assignment is locked or not yet released
locked_status=$(curl -s "https://ucsb-ling110.github.io/classroom50/$classname/assignments.json" | jq ".assignments[] | select(.slug == \"assignment$1\") | .locked")
[[ "$locked_status" == "true" ]] && assignment_locked=1 || assignment_locked=0
release_timestamp=$(curl -s "https://ucsb-ling110.github.io/classroom50/$classname/assignments.json" | jq -r ".assignments[] | select(.slug == \"assignment$1\") | .available_from")
if [[ "$release_timestamp" == "null" ]]; then
    assignment_released=1
else
    release_epoch=$(date -d $release_timestamp +%s)
    now_epoch=$(date +%s)
    assignment_released=$(( now_epoch >= release_epoch))
fi
if (( assignment_locked )) && (( assignment_released )); then
    echo "Error: assignment $1 is currently unavailable"
    echo "Please contact the instructor to check when it will be available"
    echo ""
    exit 1
elif ! (( assignment_released )); then
    echo "Error: assignment $1 has not been released yet"
    echo "Please try again after the scheduled release date"
    echo ""
    exit 1
fi

# Accept assignment
gh student accept ucsb-ling110 $classname assignment$1 > /dev/null 2>&1

# Clone repo
git clone https://github.com/ucsb-ling110/$classname-assignment$1-$gitname.git $HOME/assignments/assignment$1 > /dev/null 2>&1
exitcode=$?

# Exception handling
if [ $exitcode == 0 ]; then
    echo "Assignment $1 ready in assignments/assignment$1"
else
    echo "Error getting assignment $1"
    echo ""
    echo "Please contact the instructor"
fi

echo ""