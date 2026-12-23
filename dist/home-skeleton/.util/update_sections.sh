#!/bin/bash
# Pull sections repo
git -C $HOME/sections pull --no-commit > /dev/null 2>&1
exitcode=$?
echo ""
# Exception handling
if [ $exitcode == 0 ]; then
    echo "Successfully updated sections folder!"
else
    echo "Error updating sections folder!"
    echo ""
    echo "Please contact the instructor"
fi
echo ""