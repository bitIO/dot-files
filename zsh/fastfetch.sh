#cspell:words fastfetch

# check if fastfetch is installed
if ! command -v fastfetch &> /dev/null; then
    echo "fastfetch is not installed. Install it with brew: "
    echo "  brew install fastfetch"
    return 1
fi

# Check if fastfetch.lock exists; if it does, check if it has been updated today. If not, run fastfetch and update the lock file.
if [ -f "$HOME/.fastfetch.lock" ]; then
    last_run=$(stat -f "%Sm" -t "%Y-%m-%d" "$HOME/.fastfetch.lock")
    today=$(date +"%Y-%m-%d")
    if [ "$last_run" != "$today" ]; then
        fastfetch
        touch "$HOME/.fastfetch.lock"
    fi
else
    fastfetch
    touch "$HOME/.fastfetch.lock"
fi
