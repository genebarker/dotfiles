#!/bin/bash

# Generate the tmux cheatsheet from the CHEATSHEET block in tmux.conf.
# Output keeps its slot in the Warp-H rotation. Rerun after editing
# the block.
#
# tmux.conf convention: the block runs from its banner to the next
# '# ---' line; inside, a '# == name ==' line starts a section and a
# '# <key>  <label>' line is one row, two or more spaces between them.
# Curation, not scraping: no row in the block, nothing on the sheet.

SRC="$HOME/dotfiles/tmux.conf"
OUT="$HOME/fileboxes/filed/cheatsheets/2-tmux-cheatsheet.pdf"
COL_WIDTH=35

# one "Section<TAB>Key<TAB>Label" line per row in the block
cheatsheet_rows() {
    awk '
        /^# CHEATSHEET/ { state = 1; next }
        state == 0 || /^[ \t]*$/ { next }
        /^# -+$/ { if (state == 2) exit; state = 2; next }
        /^# == .* ==$/ {
            section = $0; gsub(/^# == | ==$/, "", section); next
        }
        {
            line = $0; sub(/^# /, "", line)
            match(line, /  +/)
            print section "\t" substr(line, 1, RSTART - 1) \
                "\t" substr(line, RSTART + RLENGTH)
        }
    ' "$SRC"
}

# "<table> <key>" for every key the running tmux has bound
live_keys() {
    tmux list-keys | awk '{
        for (i = 1; i < NF; i++) if ($i == "-T") {
            key = $(i + 2); sub(/^\\/, "", key)
            sub(/\\\\$/, "\\", key); print $(i + 1), key; break
        }
    }'
}

# warn about rows whose key isn't bound; it can't tell if a label is wrong
warn_unbound() {
    live_keys > "$TMP/live" 2> /dev/null
    if [ ! -s "$TMP/live" ]; then
        echo "tmux isn't running, skipped the key check"
        return
    fi
    awk -F'\t' '
        FNR == NR { split($0, l, " "); live[l[1], l[2]] = 1; next }
        function check(key) {
            if (key == "^-") key = "^_"
            if (key ~ /^\^./) key = "C-" substr(key, 2)
            if ($1 == "no prefix") ok = (("root", key) in live)
            else if ($1 == "copy mode")
                ok = (("copy-mode-vi", key) in live || ("prefix", key) in live)
            else ok = (("prefix", key) in live)
            if (!ok) print "WARNING: not bound: " key " (" $1 ": " $3 ")"
        }
        $2 == "HJKL" { for (i = 1; i <= 4; i++) check(substr($2, i, 1)); next }
        $2 == "1-9" { for (i = 1; i <= 9; i++) check(i ""); next }
        { n = split($2, k, " "); for (i = 1; i <= n; i++) check(k[i]) }
    ' "$TMP/live" "$TMP/rows"
}

# whole sections side by side in three columns, moving to the next
# column once the current one holds its third of the lines
three_columns() {
    awk -F'\t' -v w="$COL_WIDTH" '
        function add(s) { cell[c, ++len[c]] = s; if (len[c] > max) max = len[c] }
        FNR == NR { total += ($1 != prev) ? 4 : 1; prev = $1; next }
        FNR == 1 { c = 1; prev = "" }
        $1 != prev {
            if (prev != "") {
                if (c < 3 && len[c] >= total / 3 - 1) c++
                else add("")
            }
            add(toupper($1)); add("------------------------------"); prev = $1
        }
        { add(sprintf("%-7s %s", $2, $3)) }
        END {
            for (i = 1; i <= max; i++) {
                out = sprintf("%-" w "s%-" w "s%s", cell[1, i], cell[2, i], cell[3, i])
                sub(/ +$/, "", out); print out
            }
        }' "$TMP/rows" "$TMP/rows"
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cheatsheet_rows > "$TMP/rows"
warn_unbound

{
    echo "MY TMUX   prefix = Ctrl-minus (^-)"
    echo
    three_columns
    echo
    echo "Generated $(date '+%Y-%m-%d') from tmux.conf by tmux-gen-cheatsheet.sh"
} > "$TMP/sheet.txt"

cupsfilter -o landscape -o cpi=10 -o lpi=4 "$TMP/sheet.txt" \
    > "$OUT" 2> /dev/null
echo "Wrote $OUT"
