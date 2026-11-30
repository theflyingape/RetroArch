# source from menu
oneshot() {
	frame "\e[uAvalon Might & Magic (.NET) ${OFF}Technological Fossil 20${ON}26${OFF}"
	frame "" 2
	frame "An AI re-imagined classic of the turn-based adventure party!" 2
	frame "Built-in HELP on how to play." 2
	if anykey ; then
		audio "sounds/bravery.mp3"
		reset
		cage -s $RA/bin/AVAMMB1
		gameover
	fi
}
