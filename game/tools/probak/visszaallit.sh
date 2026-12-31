#!/usr/bin/env bash
# Ha a gép két kör között újraindult: visszateszi a próbaeszközöket és a Godotot a munkamappába.
S=/tmp/claude-0/s/137674499259/scratchpad; mkdir -p $S/godot $S/gal
cd "$(dirname "$0")"; for f in *.sh *.gd *.js; do [ -e "$S/$f" ] || cp "$f" "$S/"; done
U=https://github.com/godotengine/godot-builds/releases/download/4.8-stable
G=$S/godot/Godot_v4.8-stable_linux.x86_64
[ -x $G ] || { curl -sSL -o $S/godot/godot.zip $U/Godot_v4.8-stable_linux.x86_64.zip && unzip -oq $S/godot/godot.zip -d $S/godot && chmod +x $G; }
T=~/.local/share/godot/export_templates/4.8.stable
[ -e $T/web_nothreads_release.zip ] || { mkdir -p $T && curl -sSL -o $S/godot/t.tpz $U/Godot_v4.8-stable_export_templates.tpz && unzip -oqj $S/godot/t.tpz 'templates/web_nothreads*' 'templates/version.txt' -d $T && rm -f $S/godot/t.tpz; }
$G --version
