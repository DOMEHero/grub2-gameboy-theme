#!/bin/bash

check()
{
	if command -v $1 > /dev/null 2>&1
	then
		prompt -v "\"$1\" found @ $(command -v $1)"
	else
		prompt -e "\"$1\" not found but is required, please install it."
		exit 1
	fi
}

check_dependencies()
{
	check ffmpeg
	check magick

	# check for grub-mkfont or grub2-mkfont
	for mkfont in grub-mkfont grub2-mkfont
	do
	    if command -v $mkfont > /dev/null 2>&1; then
		prompt -v "\"$mkfont\" found @ $(command -v $mkfont)"
		GAMEBOY_MKFONT=$mkfont
		return 0
	    else
		prompt -v "\"$mkfont\" not found"
	    fi
	done
	
	if [ -z "${GAMEBOY_MKFONT}" ]; then
	    prompt -e "grub-mkfont nor grub2-mkfont found, but atleast one is required"
	    exit 1
	fi
}

