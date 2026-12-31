cd /home/user/seagarden-street/game
G=/tmp/claude-0/s/137674499259/scratchpad/godot/Godot_v4.8-stable_linux.x86_64
o=$(timeout ${T:-56} $G --headless --fixed-fps 60 -s tools/majom_robot.gd -- "$@" 2>&1 | grep -E "majom|SCRIPT|^ERROR|Invalid| at: .*\.gd" | grep -v "custom_samplers\|majom_robot.gd:\|resources still\|ObjectDB" | sort | uniq -c | sort -rn | head -8)
echo "## $*"; echo "$o"
