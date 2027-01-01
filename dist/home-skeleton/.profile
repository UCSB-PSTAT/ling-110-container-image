alias get_assignment='bash ~/.util/get_assignment.sh'
alias submit_assignment='bash ~/.util/submit_assignment.sh'
alias update_sections='bash ~/.util/update_sections.sh'
alias get_placement='bash ~/.util/get_placement.sh'
alias test_placement='bash ~/.util/test_placement.sh'
alias submit_placement='bash ~/.util/submit_placement.sh'
alias link_github='source ~/.util/link_github.sh'

if [ -f "$HOME/.classname" ] && [ -s "$HOME/.classname" ]; then
    export classname=$(cat $HOME/.classname)
fi
if [ -f "$HOME/.gitname" ] && [ -s "$HOME/.gitname" ]; then
    export gitname=$(cat $HOME/.gitname)
fi