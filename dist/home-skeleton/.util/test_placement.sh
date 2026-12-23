#!/bin/bash
# Test placement and optionally submit
echo ""

if ! [ -d "$HOME/placement-test" ]; then
        echo "Error: you do not have the placement test"    
else

    # Run tests
    python $HOME/placement-test/.test/create_testdata_placement.py
    python $HOME/placement-test/.test/test_placement.py
    echo ""

    # Check submission
    read -n 1 -p "Do you want to submit (y/n)? " answer
    echo ""
    echo ""
    case $answer in
        y|Y )
            bash $HOME/.util/submit_placement.sh --no-run
        ;;
        * )
            echo "Not submitting placement test"
        ;;
    esac
fi
echo ""