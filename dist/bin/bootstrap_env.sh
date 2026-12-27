#!/bin/bash

# Run once on initial setup only
if ! [ -f /home/jovyan/.SETUP-COMPLETE ]; then

    # Copy home skeleton
    cp -r /opt/ling110/home-skeleton/. /home/jovyan

    # Set global gitignore
    git config --global core.excludesFile /home/jovyan/.gitignore

fi
# Create flag to prevent future runs
touch /home/jovyan/.SETUP-COMPLETE
