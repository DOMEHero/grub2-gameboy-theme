#!/bin/bash

for file in `ls *.png`; do
	magick convert $file -fill "#1a1f38" -colorize 100 -colorspace RGB $file
done

