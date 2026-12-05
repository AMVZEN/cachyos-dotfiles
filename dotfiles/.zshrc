source /usr/share/cachyos-zsh-config/cachyos-config.zsh

# SLSsteam: Add wrapper to PATH (deduplicated)
case ":$PATH:" in
    *":$HOME/.local/share/SLSsteam/path:"*) ;;
    *) export PATH="$HOME/.local/share/SLSsteam/path:$PATH" ;;
esac
