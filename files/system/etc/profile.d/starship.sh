# Starship prompt for interactive bash. Your own ~/.config/starship.toml wins.
if [[ -n $BASH_VERSION && $- == *i* ]]; then
    [[ -f ~/.config/starship.toml ]] || export STARSHIP_CONFIG=/etc/starship.toml
    eval "$(starship init bash)"
fi
