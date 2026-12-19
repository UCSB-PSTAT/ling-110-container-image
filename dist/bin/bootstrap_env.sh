#!/bin/bash

# Run once on initial setup only
if [ -f "$HOME/.SETUP-COMPLETE" ]; then

    # Copy home skeleton
    cp -r /opt/ling110/home-skeleton/. "$HOME/"

    # Set global gitignore
    git config --global core.excludesFile "$HOME/.gitignore"

fi
# Create flag to prevent future runs
touch $HOME/.SETUP-COMPLETE