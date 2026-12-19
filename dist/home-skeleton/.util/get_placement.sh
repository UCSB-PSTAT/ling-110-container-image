#!/bin/bash
# Clone placement repo
echo ""

# Don't go on if GitHub is not linked
if ! gh auth status >/dev/null 2>&1 || [ -z $gitname ]; then
    echo "Error: your GitHub account is not linked!"
    echo "Please run link_github"
    echo ""
    echo "If errors persist, contact the instructor"
    exit 1
fi

# Don't go on if placement is already started
if [ -d "$HOME/placement-test" ]; then
    echo "Error: you have already retrieved the placement test!"
    exit 1
fi

# Accept placement
gh student accept ucsb-ling110 $classname placement > /dev/null 2>&1

# Clone repo
git clone https://github.com/ucsb-ling110/$classname-placement-$gitname.git $HOME/placement-test > /dev/null 2>&1
exitcode=$?

# Exception handling
if [ $exitcode == 0 ]; then
    echo "Placement test ready in placement-test folder"
else
    echo "Error getting placement test!"
    echo ""
    echo "Please contact the instructor"
fi

echo ""