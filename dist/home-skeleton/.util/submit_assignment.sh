#!/bin/bash
# Submit assignment
echo ""

#Handling of invalid assignment code
if [ -z "$1" ]; then
    # No code provided
    echo "Error: you did not provide an assignment number"
    echo "The command should look like: submit_assignment 1"
    echo ""
    exit 1
elif ! [[ "$1" =~ ^[0-9]+$ ]]; then
    echo "Error: $1 is not a valid assignment number"
    echo "The command should look like: submit_assignment 1"
    echo ""
    exit 1
elif ! [ -d "$HOME/assignments/assignment$1" ]; then
    echo "Error: you do not have assignment $1"
    echo ""
    exit 1
elif [ -f "$HOME/assignments/assignment$1/.FINAL" ]; then
    echo "Error: you have already submitted assignment $1"
    echo "If you need to resubmit, contact the instructor"
    echo ""
    exit 1
fi

# Set working directory
cd $HOME/assignments/assignment$1

# Check for changes to tester script
if ! git diff --quiet HEAD -- tester.py; then
  echo "Error: you appear to have modified the autograder tests for Part 2"
  echo "The instructor will be notified"
  echo ""
  touch .MODIFIED-TEST
  echo "Please wait while the tests are reset and the notebook is rerun..."
  echo ""
  git restore --staged --worktree tester.py > /dev/null 2>&1
  jupyter nbconvert --to notebook --execute --inplace --allow-errors assignment$1.ipynb > /dev/null 2>&1
  echo "Done rerunning notebook, continuing to submit assignment..."
  echo ""
fi

# Get timestamp
submit_epoch=$(date +%s)

# Push autocommits
git push -u origin autosave > /dev/null 2>&1
exitcode=$?
if [ $exitcode != 0 ]; then
    echo "Error submitting assignment $1!"
    echo ""
    echo "Please contact the instructor"
fi

# Submit
gh student submit 1>/dev/null
exitcode=$?

# Post-processing
if [ $exitcode == 0 ]; then
    # Add flag to block future submissions
    touch .FINAL
    
    # Calculate lateness
    echo ""
    due_timestamp=$(curl -s "https://ucsb-ling110.github.io/classroom50/$classname/assignments.json" | jq -r ".assignments[] | select(.slug == \"assignment$1\") | .due")
    due_epoch=$(date -d $due_timestamp +%s)
    seconds_late=$((submit_epoch - due_epoch - 600))
    if (( $seconds_late <= 0 )); then
        echo "Your submission was on time"
        echo "There is no lateness penalty"
    else
        days_late=$(((seconds_late / 86400) + 1))
        echo "Your submission was $days_late (partial) days late"
        if (( $days_late > 4 )); then
            echo "Only Part 2 will be graded, for a maximum of 50 points"
            echo "This grading will be done by the autograder; you will not receive any feedback"
        else
            echo "If you have used up all of your late days, your maximum grade will be capped by 10 points for each (partial) day late"
        fi
    fi

else
    echo "Error submitting assignment $1!"
    echo ""
    echo "Please contact the instructor"
fi
echo ""