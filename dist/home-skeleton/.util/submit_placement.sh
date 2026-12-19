#!/bin/bash
# Submit placement test
echo ""

# Don't go on if placement is not retrieved
if ! [ -d "$HOME/placement-test" ]; then
    echo "Error: you do not have the placement test"    
    echo ""
    exit 1
fi

# Set working directory
cd $HOME/placement-test

# Create testdata if not already done
if [ "$1" != "--no-run" ]; then
    python .test/create_testdata_placement.py
fi

# Submit
gh student submit 1>/dev/null
exitcode=$?

# Exception handling
if ! [ $exitcode == 0 ]; then
    echo "Error submitting placement test!"
    echo ""
    echo "Please contact the instructor"
fi

echo ""