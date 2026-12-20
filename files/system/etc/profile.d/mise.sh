# mise for interactive bash. Your tools go in ~/.config/mise/config.toml.
if [[ -n $BASH_VERSION && $- == *i* ]]; then
    eval "$(mise activate bash)"
fi
