#!/bin/bash

if pidof retroarch ; then
    echo -n "MENU_TOGGLE" | nc -u -w1 127.0.0.1 55355
fi

exit
