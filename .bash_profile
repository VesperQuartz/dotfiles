#
# ~/.bash_profile
#

[[ -f ~/.bashrc ]] && . ~/.bashrc
. "/home/brown/.local/share/cargo/env"

source /home/brown/.config/broot/launcher/bash/br

export PATH="/home/brown/.local/share/solana/install/active_release/bin:$PATH"
. "/home/brown/.deno/env"
source /home/brown/.local/share/bash-completion/completions/deno.bash
# Vite+ bin (https://viteplus.dev)
. "$HOME/.vite-plus/env"
