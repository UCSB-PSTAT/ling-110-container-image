#!/bin/bash
# Link JupyterLab to GitHub
echo ""

# Confirm if GitHub account is already logged in
make_auth=true
if gh auth status >/dev/null 2>&1 && ! [ -z $gitname ]; then
    echo "You have already linked JupyterLab to GitHub account $gitname"
    while true; do
        read -n 1 -p "Do you want to set up the link again, for example to change GitHub accounts? [y/n] " answer
        echo ""
        case $answer in
            y|Y )
                make_auth=true
                # Rename assignments and sections folders
                mv $HOME/assignments $HOME/assignments_$gitname 2>/dev/null
                mv $HOME/sections $HOME/sections_$gitname 2>/dev/null
                echo ""
                echo ""
                break
                ;;
            n|N )
                make_auth=false
                echo ""
                echo ""
                echo "Not setting up the link again"
                echo ""
                break
                ;;
            * )
                echo "Invalid input"
                ;;
        esac
    done
fi

# Proceed with authorization
if [ "$make_auth" == true ] ; then
    # Log in with GitHub CLI
    gh auth login -s workflow,admin:org --clipboard=false 1>/dev/null
    exitcode=$?
    # Do not proceed if authorization was not successful
    if [ $exitcode == 1 ]; then
        echo ""
        echo ""
        echo "There was an error logging into GitHub"
        echo "Please try linking again"
        echo "If the error persists, contact the instructor"
        echo ""
        # Restore assignment and section folders if previously signed in
        if ! [ -z $gitname ]; then
            mv $HOME/assignments_$gitname $HOME/assignments 2>/dev/null
            mv $HOME/sections_$gitname $HOME/sections 2>/dev/null
        fi
        return 1
    fi
    
    # Store github username
    gh api user --jq .login > $HOME/.gitname
    export gitname=$(cat .gitname)
    
    # Store class name
    gh api user/teams --paginate --jq '.[] | select(.organization.login == "ucsb-ling110") | .slug' | grep -oP "(?<=classroom50-)ling-110-.{3}(?=-.+)" > $HOME/.classname
    # If class name is empty, throw a verification error
    if ! [ -s "$HOME/.classname" ]; then
        echo ""
        echo ""
        echo "There was an error connecting to classroom50 through GitHub"
        echo "Please ensure that you have received and accepted the invitation to classroom50 via e-mail, and that you are using the same GitHub account here that you used to accept the invitation"
        echo "You can check by visiting https://classroom50.org/ucsb-ling110 and logging in; if you can't access the LING 110 classroom at this link, you haven't accepted the invitation"
        echo ""
        echo "If you need the invitation to sent again, or if the error persists, contact the instructor"
        echo ""
        # Restore assignment and section folders if previously signed in
        if ! [ -z $gitname ]; then
            mv $HOME/assignments_$gitname $HOME/assignments 2>/dev/null
            mv $HOME/sections_$gitname $HOME/sections 2>/dev/null
        fi
        gh auth logout > /dev/null 2>&1
        return 1
    fi
    export classname=$(cat .classname)
    
    # Add credential helpers for regular git usage
    gh auth setup-git
    
    # Store git config for committing
    git config --global user.name "$(gh api user --jq '.name // .login')"
    git config --global user.email "$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')"
    
    # Install gh student extension
    if ! gh student --version > /dev/null 2>&1; then
        echo ""
        echo ""
        echo "Installing classroom50 GitHub tool..."
        gh extension install foundation50/gh-student > /dev/null 2>&1
        exitcode=$?
        
        if [ $exitcode == 0 ]; then
            echo "Successfully installed classroom50 GitHub tool!"
        else
            # Restore assignment and section folders if previously signed in
            if ! [ -z $gitname ]; then
                mv $HOME/assignments_$gitname $HOME/assignments 2>/dev/null
                mv $HOME/sections_$gitname $HOME/sections 2>/dev/null
            fi
            echo "Error installing classroom50 GitHub tool!"
            echo "Please contact the instructor"
            echo ""
            gh auth logout > /dev/null 2>&1
            return 1
        fi
    fi
    
    # Check for existing assignments and sections folders to restore
    if [ -d $HOME/assignments_$gitname ]; then
        mv $HOME/assignments_$gitname $HOME/assignments 2>/dev/null
        mv $HOME/sections_$gitname $HOME/sections 2>/dev/null
    else
        # Set up assignments and sections folders
        echo ""
        echo ""
        echo "Subscribing to assignments and sections folders..."
        mkdir -p $HOME/assignments
        git clone https://github.com/ucsb-ling110/sections.git $HOME/sections > /dev/null 2>&1
        exitcode=$?
        
        # Exception handling
        if [ $exitcode == 0 ]; then
            echo "Successfully subscribed to folders!"
        else
            rm -rf sections
            rm -rf assignments
            # Restore assignment and section folders if previously signed in
            if ! [ -z $gitname ]; then
                mv $HOME/assignments_$gitname $HOME/assignments 2>/dev/null
                mv $HOME/sections_$gitname $HOME/sections 2>/dev/null
            fi
            echo "Error subscribing to folders!"
            echo "Please check that your GitHub account is signed up for the course on classroom50"
            echo ""
            echo "Contact the instructor to get help"
            echo ""
            gh auth logout > /dev/null 2>&1
            return 1
        fi
    fi
    echo ""
    echo ""
    echo "You have successfully linked JupyterLab to GitHub!"
    echo ""
fi
