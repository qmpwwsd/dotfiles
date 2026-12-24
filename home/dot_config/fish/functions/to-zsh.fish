function to-zsh --description 'Switch this terminal to zsh'
    set -gx SHELL /bin/zsh
    exec /bin/zsh -l
end
