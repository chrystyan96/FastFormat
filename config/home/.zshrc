# NVM
source /usr/share/nvm/init-nvm.sh

# Starship prompt
if command -v starship >/dev/null 2>&1; then
  export STARSHIP_CONFIG="$HOME/.config/zsh/starship.toml"
  eval "$(starship init zsh)"
fi
