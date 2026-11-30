# source from menu
xy=1024
oneshot() {
	compete "Ghosts'n Goblins${OFF} (c) 09/19${ON}85 Capcom"
	frame "${PAD}   ${KEY} ${UP} ${OFF}" 2
	frame "${PAD}${KEY} ${LEFT} ${OFF}${ON}${HBAR}${CROSS}${HBAR}${OFF}${KEY} ${RIGHT} ${OFF}  ${KEY}${RED} HIT ${OFF}  ${KEY} JUMP ${OFF}" 2
	frame "${PAD}   ${KEY} ${DOWN} ${OFF}" 2
    if anykey ; then
	    if [ "$got" = "n" ]; then
            pi500 mame fire2
            qstart -L mame2003_plus "$RA/roms/MAME 2003-Plus/gngt.zip"
	    else
            pi500 game fire2
            cheevos -L fbneo "$RA/roms/MAME/gng.zip"
	    fi
    fi
}
