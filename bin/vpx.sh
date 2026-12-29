#!/bin/bash
#
# Desktop Visual Pinball DX launch
RA=/retroarch

# prompt player
#	-icon-name "input-gaming" \
TABLE=$( zenity --list --timeout=300 --width=688 --height=788 \
	--title="Visual Pinball X" \
	--text="\t\t\t\t<big>Press <tt><b>ESC</b></tt> to quit game\n</big>\n\t\t\t&#8230; <i>running</i> <tt>VPinballX</tt> content <b>hotkeys</b>\n\t\t\t<tt><b>   F12   </b></tt>show game menu\n\t\t\t<tt><b>    5    </b></tt>Coin(s)\n\t\t\t<tt><b>    1    </b></tt>Player START\n\t\t\t<tt><b> RETURN  </b></tt>Ball plunger\n\t\t\t<tt><b>  SHIFT  </b></tt>Left/Right flippers\n\t\t\t<tt><b>   CTRL  </b></tt>Left/Right for magna-saves\n\t\t\t<tt><b> Z bar / </b></tt>Left/Center/Right nudge\n\t\t\t<big>\n\t\t&#127482;&#127480;<tt> </tt><span foreground='red'><b>V</b>intage <b>E</b>lectronics</span> / <span foreground='blue'><b>T</b>imeless <b>O</b>dyssey</span>\n\t\t\t</big><tt>    </tt>&#169;2021-2026<tt> </tt><span foreground='midnight blue' underline='none'><a href='https://github.com/theflyingape' title='GitHub'>The Flying Ape &#128279; </a></span>\n" \
	--cancel-label="🚫 Exit to Desktop" --ok-label="🎮 Shall we play a game?" \
	--column="table" --column="Table Name" --column="Description" \
	--hide-column=1 --print-column=1 \
		"Black Knight (Williams 1980)" "Black Knight" "magna-save & multi-level - Williams 1980" \
		"Eight Ball Deluxe (Bally 1981)" "Eight Ball Deluxe" "rack'em up - Bally 1981" \
		"Genie (Gottlieb 1979)" "Genie" "widebody with 5 flippers - Gottlieb 1979" \
		"Medieval Madness (Williams 1997)" "Medieval Madness" "destroy 6 castles - Williams 1997" \
		"Playboy (Bally 1978)" "Playboy" "classic solid-state machine - Bally 1978" \
)
declare -i PLAY=$?

# do as directed
if [ $PLAY -eq 0 ]; then
	$RA/scripts/pi500+.py clear mame
	./VPinballX_BGFX -play "tables/${TABLE}.vpx"
	$RA/scripts/pi500+.py reset
fi

# Goodbye! Please call again.
exit
