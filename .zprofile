# Homebrew: /opt/homebrew on macOS (Apple Silicon), /home/linuxbrew/.linuxbrew
# on Linux. Only evaluated when brew is actually installed.
if [[ "$OSTYPE" == darwin* ]] && [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# Python 3.13 from the macOS framework installer (Linux uses its own python).
if [[ "$OSTYPE" == darwin* ]]; then
    # The original path is saved in .zprofile.pysave
    PATH="/Library/Frameworks/Python.framework/Versions/3.13/bin:${PATH}"
fi
export PATH
export PATH="$HOME/.npm-global/bin:$PATH"

# Pi coding agent: keep its agent dir with the other XDG-style configs
export PI_CODING_AGENT_DIR="$HOME/.config/pi/agent"
