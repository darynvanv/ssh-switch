# ssh-switch

Switch SSH key, Git commit name and email, and GitHub CLI account together, from
the terminal or from an icon next to the clock in the Omarchy bar.

Needs `jq`, `gum` and, for GitHub CLI accounts, `gh`.

    ./install.sh      # installs the command and the bar widget
    ssh-switch help

Profiles are stored in `~/.config/ssh-switch/profiles.json`, outside this repository.
