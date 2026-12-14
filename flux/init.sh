#!/bin/bash 

#mkdir -p "$HOME/.config/flux/ai-brute" "$HOME/.flux" \
#         "$HOME/radmta/logs" "$HOME/radmta/run" "$HOME/radmta/surreal"


# this starts the flux broker here:
flux start -o,--config-path="./flux-config.toml"


#  bash -c 'printf "%s\n" "$FLUX_URI" > "$HOME/.flux/uri"; exec sleep infinity'

