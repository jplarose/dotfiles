#######################################################
# Aliases
#######################################################

# Common Aliases
alias ls='ls -lah --color=auto'
alias grep='grep --color=auto'
alias rg='rg -. -M 100 -i --no-messages --color=auto'
alias yt='yt-dlp -f "bv*+ba/b" --merge-output-format mp4 --embed-metadata --embed-thumbnail --write-sub --write-auto-sub --sub-lang "en.*" --convert-subs srt'
alias cx='npm install -g @openai/codex'

# Custom Aliases
alias dev='cd "$DEV_DIRECTORY"'
alias ss='cbonsai -l -t 0.75 -i -w 10 -L 75 -M 12'
alias sshmsg='send-ssh-msg'

# Git Aliases
alias gnew='git fetch && git pull'
alias glog='git log --graph -n 20 --date=short --pretty=format:"%C(auto)%h%C(reset) %C(green)%ad%C(reset) %C(blue)%an%C(reset)%C(auto)%d%C(reset) %s %C(yellow)"'
# alias gdiff='git difftool'
alias gmerge='git mergetool'

# VPN Aliases
alias vpnup='sudo wg-quick up Framework'
alias vpndown='sudo wg-quick down Framework'
alias vpnstatus='sudo wg show'

alias ymedia='y /mnt/nfs/media'

alias puddletag='QT_QPA_PLATFORM=xcb puddletag'

# Reset the waybar styling to pick up changes
alias waybset='killall -SIGUSR2 waybar'

# Zellij template chooser
alias zellij='zellij --layout "$ZELLIJ_LAYOUT_NAME"'

#######################################################
# Custom Functions
#######################################################

# Cleanup empty folders after using rmusic to move things around
rmusic-cleanup() {
    if [[ -z "$1" ]]; then
        echo "Usage: rmusic-cleanup <directory>" >&2
        return 1
    fi

    if [[ ! -d "$1" ]]; then
        echo "Directory does not exist: $1" >&2
        return 1
    fi

    find "$1" -mindepth 1 -depth -type d ! -name '_staging' -empty -delete
}

# Yazi wrapper to quit to the selected directory
y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}

# Wrapper for running toontrack via wine
toontrack() {
    WINEPREFIX="$HOME/.wine-toontrack" wine "$@"
}

# Update call for all my system packages and flatpaks
sysupdate() {
    paru -Syu && flatpak update -y
}

# Pass the machine-local library directory to beets when BEETS_DIR is set.
beet() {
  if [[ -n "${BEETS_DIR:-}" ]]; then
    command beet --directory "$BEETS_DIR" "$@"
  else
    command beet "$@"
  fi
}

# yt-dlp Playlist and Formatting
yta() {
  source "$HOME/.local/lib/yta/functions.bash" || return
  yta_run "$@"
}

#Combine common git commands into a single command
gitit() {
  local msg=""

  # Parse -m "message"
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -m|--message)
        shift
        msg="$1"
        ;;
      *)
        echo "Unknown argument: $1"
        return 1
        ;;
    esac
    shift
  done

  if [[ -z "$msg" ]]; then
    echo "Commit message required: gitit -m \"your message\""
    return 1
  fi

  git add . &&
  git commit -m "$msg" &&
  git push
}

# Git shortcuts for interactive Bash sessions.

unalias gdiff 2>/dev/null || true
gdiff() {
    local arg args=''

    # Build a Lua argument list so Neovim preserves shell argument boundaries.
    for arg in "$@"; do
        arg=${arg//\\/\\\\}
        arg=${arg//\"/\\\"}
        arg=${arg//$'\n'/\\n}
        arg=${arg//$'\r'/\\r}
        args+="\"$arg\","
    done

    nvim -c "lua vim.cmd({ cmd = 'CodeDiff', args = { $args } })"
}

__uconfig_git_rebase_main() {
    local current_branch
    local main_branch

    if [[ "$#" -ne 0 ]]; then
        printf '%s\n' 'rbmain: does not accept arguments' >&2
        return 2
    fi

    main_branch="$(command git config --get uconfig.mainbranch 2>/dev/null)" || main_branch="main"

    current_branch="$(command git branch --show-current)" || return

    if [[ -z "$current_branch" ]]; then
        printf '%s\n' 'rbmain: not on a branch' >&2
        return 1
    fi

    if [[ "$current_branch" == "$main_branch" ]]; then
        printf 'rbmain: already on %s\n' "$main_branch" >&2
        return 1
    fi

    command git switch "$main_branch" &&
        command git pull --ff-only origin "$main_branch" &&
        command git switch "$current_branch" &&
        command git rebase "$main_branch"
}

gitt() {
    case "${1-}" in
        ..)
            shift
            command git switch - "$@"
            ;;
        rbmain)
            shift
            __uconfig_git_rebase_main "$@"
            ;;
        *)
            command git "$@"
            ;;
    esac
}

g() {
    gitt "$@"
}

sub-check() {
    cd bhce || return
    command git status
    if [[ -n "$(command git status --porcelain)" ]]; then
        cd - >/dev/null
        return 1
    fi
    cd - >/dev/null &&
        command git add bhce &&
        command git rebase --continue
}

# Keep this inventory up to date as interactive commands change.
rx() {
    command cat <<'EOF'
Functions
  beet [ARGS...]                   Run beets using BEETS_DIR when set.
  gdiff [CODEDIFF_ARGS...]         Open CodeDiff in Neovim.
  gitit -m "MESSAGE"               Stage changes under the current directory, commit, and push.
  gitt <GIT_ARGS...>               Run Git with the same shortcuts as g.
  rmusic-cleanup <DIRECTORY>       Delete empty subdirectories except those named _staging.
  sysupdate                        Update system packages with paru, then update Flatpaks.
  toontrack <PROGRAM> [ARGS...]    Run a program in the Toontrack Wine prefix.
  y [PATH]                         Open Yazi and cd to the directory you quit from.
  yta [OPTIONS] <URL> [URL...]     Download FLAC audio and import it into beets.
  yta --releases <URL> [OPTIONS]   Download releases from a YouTube Music collection.
  yta --help                       Show download, chapter, and import options.

Aliases
  cx                               Install or update Codex globally with npm.
  dev                              Go to the directory set in DEV_DIRECTORY.
  glog                             Show the last 20 Git commits as a graph.
  gmerge                           Open Git's configured merge tool.
  gnew                             Fetch and pull Git changes.
  ss                               Start the animated cbonsai display.
  sshmsg -H <HOST> -u <USER> -m <MESSAGE> [-t <TITLE>] [-p <PRIORITY>]
      Send a desktop notification over SSH with send-ssh-msg.
  vpnup / vpndown / vpnstatus      Start or stop Framework VPN, or show WireGuard status.
  waybset                          Reload Waybar.
  ymedia                           Open the media share in Yazi.
  yt <URL> [OPTIONS]               Download MP4 video with metadata, thumbnail, and English subtitles when available.
  zellij [ARGS...]                 Start Zellij with the preset in ZELLIJ_LAYOUT_NAME.

Scripts
  clean-metadata-tags -f <TYPE> -d <PATH>
      Clean audio metadata tags in a file or directory. See --help for options.
  hypr-lid-manager status
      Inspect the lid manager state. Run without arguments for the lid and power event actions.
  hypr-monitor-layout [--dry-run] {left|right|toggle|apply|status}
      Change or inspect the horizontal monitor layout.
  hypr-workspace-manager <ACTION> [WORKSPACE|next|previous]
      Manage Hyprland workspaces. Run without arguments for the available actions.
  rmusic [--cleanup] <SOURCE> <DESTINATION>
      Move music with mv. Use --cleanup to remove empty source subdirectories.
  split-flac [-d] [-j N] <FLAC|CUE> [CUE] | split-flac -r [-d] [-j N] <DIRECTORY>
      Split FLAC images into tagged tracks beside the image. Use -d to delete the image after success.
      Use -r for recursion and -j to process N albums at once.
  waybar-theme {default|v2.3|start}
      Switch Waybar themes or start Waybar with the saved theme.
EOF
}
