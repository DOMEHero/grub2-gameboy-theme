#!/bin/sh

cp assets/backgrounds/grub-gameboy-3440x1440.png tmp/

cp -a --no-preserve=ownership assets/icons/icons-3440x1440/*.png tmp/icons/

cp -a --no-preserve=ownership assets/fonts/* tmp/

cp config/theme-3440x1440.txt tmp/theme.txt

