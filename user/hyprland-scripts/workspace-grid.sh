#!/usr/bin/env bash
set -euo pipefail

direction=${1:-}
case "$direction" in
    left|right|up|down) ;;
    *)
        echo "Usage: ${0##*/} {left|right|up|down}" >&2
        exit 2
        ;;
esac

active_workspace=$(hyprctl -j activeworkspace)
workspace_id=$(jq -er '.id' <<< "$active_workspace")
workspace_name=$(jq -er '.name' <<< "$active_workspace")

# Workspaces 1–10 are the origins. Named workspaces encode their grid position.
x=0
y=0
if [[ $workspace_id =~ ^([1-9]|10)$ ]]; then
    base=$workspace_id
elif [[ $workspace_name =~ ^grid-([1-9]|10)_(-?(0|[1-9][0-9]*))_(-?(0|[1-9][0-9]*))$ ]]; then
    base=${BASH_REMATCH[1]}
    x=${BASH_REMATCH[2]}
    y=${BASH_REMATCH[4]}
else
    echo "Workspace '$workspace_name' is outside the grid. Start from workspace 1–10." >&2
    exit 1
fi

case "$direction" in
    left)  x=$((x - 1)); edge=left ;;
    right) x=$((x + 1)); edge=right ;;
    up)    y=$((y - 1)); edge=top ;;
    down)  y=$((y + 1)); edge=bottom ;;
esac

if (( x == 0 && y == 0 )); then
    target=$base
else
    target="name:grid-${base}_${x}_${y}"
fi

# Workspace switches simulate mouse motion. Suppress its focus changes during
# the grid move, then restore the live settings before the batch ends.
follow_mouse=$(hyprctl -j getoption input:follow_mouse | jq -er '.int | numbers')
mouse_focus_monitor=$(hyprctl -j getoption misc:mouse_move_focuses_monitor | jq -er '.int | numbers')

hyprctl --batch "keyword input:follow_mouse 0; \
keyword misc:mouse_move_focuses_monitor 0; \
keyword animation workspacesIn, 1, 2.5, easeOutQuint, slide $edge; \
keyword animation workspacesOut, 1, 2.5, easeOutQuint, slide $edge; \
dispatch workspace $target; \
keyword animation workspacesIn, 1, 1.21, almostLinear, fade; \
keyword animation workspacesOut, 1, 1.94, almostLinear, fade; \
keyword input:follow_mouse $follow_mouse; \
keyword misc:mouse_move_focuses_monitor $mouse_focus_monitor"
