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
	check grub-mkfont
	check magick
}

