# source from menu
oneshot() {
	frame "${DIM}Miss-O${OFF} using Visual Pinball X - 2/19${ON}69 Williams"
	frame 
	frame "Played 19${ON}72${OFF} at Wawaloam Campground's recreation hall in Richmond, RI"
	frame "It's not particularly designed for the skilled player, but"
	frame "it was a magical machine to a kid."
	frame 
	frame "  ${KEY} 5 ${OFF}  coin then ${KEY} 1 ${OFF} start"
	frame "${KEY}RETURN${OFF} ball plunger and ${KEY}SHIFT${OFF} flippers"
	frame "  ${KEY}${RED}ESC${OFF}  quit"
	if anykey ; then
		cd $HOME/VPinballX &> /dev/null
        cage -s ./VPinballX_BGFX -- -Play 'tables/Miss-O (Williams 1969).vpx'
		cd - &> /dev/null
	fi
}
