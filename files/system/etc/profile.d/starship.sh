if [[ -n $BASH_VERSION && $- == *i* ]]; then
    [[ -n $STARSHIP_CONFIG || -f ~/.config/starship.toml ]] || export STARSHIP_CONFIG=/etc/starship.toml
    eval "$(starship init bash)"
fi
