#!/bin/bash

enumerate() {
	events=
	for event in /dev/input/by-id/*-event-@(joystick|kbd|mouse) ; do
		events="$events `realpath $event`"
	done
	IFS=$'\n' events=(`sort -V <<<"${events[*]}"`)
	unset IFS
	for event in /dev/input/event* ; do
		[[ " ${events[*]} " =~ " ${event} " ]] && continue
		udevadm info $event | grep -iq ID_INPUT_JOYSTICK=1 && events+=("$event")
		udevadm info $event | grep -iq ID_INPUT_KEYBOARD=1 && events+=("$event")
		#udevadm info $event | grep .*_MODEL= | grep -iq keyb && events+=("$event")
		udevadm info $event | grep -iq ID_INPUT_MOUSE=1 && events+=("$event")
	done
}

preset() {
}
