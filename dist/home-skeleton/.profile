alias get_assignment='bash ~/.util/get_assignment.sh'
alias submit_assignment='bash ~/.util/submit_assignment.sh'
alias update_sections='bash ~/.util/update_sections.sh'
alias get_placement='bash ~/.util/get_placement.sh'
alias test_placement='bash ~/.util/test_placement.sh'
alias submit_placement='bash ~/.util/submit_placement.sh'
alias link_github='source ~/.util/link_github.sh'

export classname=$(cat $HOME/.classname)
if [ -s "$HOME/.gitname" ]; then
    export gitname=$(cat $HOME/.gitname)
fi