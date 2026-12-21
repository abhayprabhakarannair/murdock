# Starship isn't in the image; install it with: mise use -g starship
if [[ -n $BASH_VERSION && $- == *i* ]] && command -v starship >/dev/null; then
    [[ -n $STARSHIP_CONFIG || -f ~/.config/starship.toml ]] || export STARSHIP_CONFIG=/etc/starship.toml
    eval "$(starship init bash)"
fi
