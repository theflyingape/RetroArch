#!/bin/bash
#
# Desktop Kiosk launch

RA=/retroarch

# set ambience
BGM="`ls -t $HOME/Music/Background/*.ogg | tail -1`"
touch "$BGM"
ln -sf "$BGM" $RA/assets/sounds/bgm.ogg
ffplay -autoexit -nodisp -loop 1 "$BGM" &> /dev/null &

# prompt player
#	-icon-name "input-gaming" \
THEME=$( zenity --list --timeout=300 --width=666 --height=766 \
	--title="Batocera EmulationStation kiosk" \
	--text="\t\t\t<big>Press <tt><b>F4</b></tt> to quit the kiosk menu\n</big>\n\t\t\t&#8230; <i>running</i> <tt>RetroArch</tt> content <b>hotkeys</b>\n\t\t\t<tt><b>BACKSPACE </b></tt>show Quick menu\n\t\t\t<tt><b>CAPS LOCK </b></tt>toggles keyboard focus\n\t\t\t<tt><b>   Delete </b></tt>close content\n\t\t\t<tt><b>      F10 </b></tt>restart content\n\t\t\t<tt><b>   PrtScn </b></tt>take a screenshot\n\n\t\t\t<i>Read the</i> <tt>HELP</tt> <i>document for full details.</i>\n\t\t\t<big>\n\t\t&#127482;&#127480;<tt> </tt><span foreground='red'><b>V</b>intage <b>E</b>lectronics</span> / <span foreground='blue'><b>T</b>imeless <b>O</b>dyssey</span>\n\t\t\t</big><tt>    </tt>&#169;2021-2026<tt> </tt><span foreground='midnight blue' underline='none'><a href='https://github.com/theflyingape' title='GitHub'>The Flying Ape &#128279; </a></span>\n" \
	--cancel-label="🚫 Exit to Desktop" --ok-label="🎮 Shall we play a game?" \
	--column="theme" --column="Theme Name" --column="Description" \
	--hide-column=1 --print-column=1 \
		"es-theme-carbon-master" "Carbon Master" "the default standard" \
		"ES-THEME-ARCADEPLANET" "Arcade Planet" "simple & playful" \
		"Hypermax-Plus-PixN" "Hypermax Plus PixN" "modern carousel interface" \
		"ES-THEME-RETRO_LUX" "Retro Lux" "compact & clean" \
)
declare -i PLAY=$?

# do as directed
killall -qw ffplay
if [ $PLAY -eq 0 ]; then
# override ES theme for desktop play
	ln -sf "$RA/.emulationstation/themesettings/${THEME}.sys" \
		"$RA/.emulationstation/es_settings.cfg"
	ln -sf $RA/.emulationstation/es_systems.all $RA/.emulationstation/es_systems.cfg
	$RA/scripts/pi500+.py clear game es
	$RA/bin/emulationstation --home $RA
	$RA/scripts/pi500+.py reset
fi

# Goodbye! Please call again.
exit
