#!/bin/bash

FONT_SIZE=$1
echo "mkfont: Pokemon GB ${FONT_SIZE}"
grub-mkfont -o ./assets/fonts/pokemon-gb-${FONT_SIZE}.pf2 -s ${FONT_SIZE} ./assets/fonts/PokemonGb-RAeo.ttf

