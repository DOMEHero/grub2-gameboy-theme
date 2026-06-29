#!/bin/sh

VERSION="v0.0.0.1"

# exit on any failure
set -e

# get base directory of project regardless from where the script is called
BASE_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

# implementations
source ${BASE_DIR}/impl/console.sh
source ${BASE_DIR}/impl/arguments.sh
source ${BASE_DIR}/impl/dependencies.sh

#######################
# Greeting
#######################

echo -e "${COLOR_GREEN}"
echo "#################################################"
echo "# GRUB-2 Bootloader GameBoy Theme"
echo "# Install script"
echo "# Version: $VERSION"
echo "#################################################"
echo -e "${COLOR_RESET}"


#######################
# Install process
#######################

parse_arguments $@
validate_arguments
check_dependencies

echo ""
prompt -i "Configuration:"
prompt -i "\t* Screen:\t\t${SCREEN_RES}"
if [ -n "$BACKGROUND_COLOR" ]; then
	prompt -i "\t* Background:\t\t${BACKGROUND_IMG} (color)"
else
	prompt -i "\t* Background:\t\t${BACKGROUND_IMG} (image)"
fi
prompt -i "\t* Asset size:\t\t${ASSETS}"
prompt -i "\t* Gameboy color:\t${GB_COLOR}"
prompt -i "\t* Gameboy position:\t${X_POS}|${Y_POS}"
prompt -i "\t* Keymap color:\t\t${KEYMAP_COLOR}"
prompt -i "\t* Content color:\t${CONTENT_COLOR}"
prompt -i "\t* Output dir:\t\t${OUTPUT_DIR}"
echo ""

if [ $ASK_AGAIN = true ]; then
	# ask user for yes/no to proceed with configuration
	read -p "Do you want to proceed? (y/n) " yn

	case $yn in
		y)
			;;
		n)
			prompt -i "Aborting..."
			exit 1
			;;
		*)
			prompt -e "Invalid response"
			exit 1
			;;
	esac
fi

prompt -i "Installing..."
echo ""


#######################
# Generate background
#######################

prompt -v "Merging background with gameboy image:"
prompt -v "+ Background: ${BACKGROUND_IMG}"
prompt -v "+ Gameboy: ${GB_IMAGE} (${GB_IMAGE_WIDTH}x${GB_IMAGE_HEIGHT})"
echo ""

if [ -n "$BACKGROUND_COLOR" ]; then
    magick -size ${SCREEN_WIDTH}x${SCREEN_HEIGHT} canvas:${BACKGROUND_COLOR} /tmp/grub2_gb_bg.png
    BACKGROUND_IMG=/tmp/grub2_gb_bg.png
fi

ffmpeg -i ${BACKGROUND_IMG} \
       -i ${GB_IMAGE} \
       -y \
       -filter_complex "overlay=x=${X_POS}:y=${Y_POS}" \
       -v 24 \
       -update true \
       ${OUTPUT_DIR}/background.png

if [ -n "$BACKGROUND_COLOR" ]; then
    rm /tmp/grub2_gb_bg.png
fi


#######################
# Generate fonts
#######################

for size in ${FONT_SIZES}; do
    prompt -v "mkfont: Pokemon GB ${size}"
    ${GAMEBOY_MKFONT} -o ${OUTPUT_DIR}/pokemon-gb-${size}.pf2 -s ${size} ./assets/fonts/PokemonGb-RAeo.ttf
done

echo ""


#######################
# Copy icons
#######################

prompt -v "Copying ${ASSETS} icons..."
cp -r --no-preserve=ownership ${ASSETS_DIR}/icons ${OUTPUT_DIR}

for file in `ls ${OUTPUT_DIR}/icons/*.png`; do
    magick $file -fill "${CONTENT_COLOR}" -colorize 100 PNG32:$file
done

prompt -v "Copying remaining ${ASSETS} assets...\n"
cp --no-preserve=ownership ${ASSETS_DIR}/select* ${OUTPUT_DIR}


#######################
# Configure theme.txt
#######################

GB_SCREEN_X=$(( X_POS + GB_SCREEN_OFFSET_X ))
GB_SCREEN_Y=$(( Y_POS + GB_SCREEN_OFFSET_Y ))
PROGRESS_BAR_X=$(( X_POS + PROGRESS_BAR_OFFSET_X ))
PROGRESS_BAR_Y=$(( Y_POS + PROGRESS_BAR_OFFSET_Y ))
KEYMAP_X=$(( X_POS + KEYMAP_OFFSET_X ))
KEYMAP_Y=$(( Y_POS + GB_IMAGE_HEIGHT + KEYMAP_OFFSET_Y ))
BOOT_TITLE_Y=$(( GB_SCREEN_Y + BOOT_TITLE_OFFSET_Y ))
BOOT_MENU_Y=$(( BOOT_TITLE_Y + BOOT_TITLE_HEIGHT ))

prompt -v "Gameboy screen at:\t\t${GB_SCREEN_X}|${GB_SCREEN_Y}"
prompt -v "Gameboy progress bar at:\t${PROGRESS_BAR_X}|${PROGRESS_BAR_Y}"
prompt -v "Keymap description at:\t\t${KEYMAP_X}|${KEYMAP_Y}"
prompt -v "Gameboy boot title at:\t\t${GB_SCREEN_X}|${BOOT_TITLE_Y}"
prompt -v "Gameboy boot menu at:\t\t${GB_SCREEN_X}|${BOOT_MENU_Y}"

sed -e "s/@SCREEN_X@/${GB_SCREEN_X}/g" \
    -e "s/@SCREEN_Y@/${GB_SCREEN_Y}/g" \
    -e "s/@PROGRESS_BAR_X@/${PROGRESS_BAR_X}/g" \
    -e "s/@PROGRESS_BAR_Y@/${PROGRESS_BAR_Y}/g" \
    -e "s/@KEYMAP_X@/${KEYMAP_X}/g" \
    -e "s/@KEYMAP_Y@/${KEYMAP_Y}/g" \
    -e "s/@BOOT_TITLE_Y@/${BOOT_TITLE_Y}/g" \
    -e "s/@BOOT_MENU_Y@/${BOOT_MENU_Y}/g" \
    -e "s/@KEYMAP_COLOR@/${KEYMAP_COLOR}/g" \
    -e "s/@CONTENT_COLOR@/${CONTENT_COLOR}/g" \
    ./config/theme-${ASSETS}.txt.in > ${OUTPUT_DIR}/theme.txt


#######################
# Done
#######################

prompt -s "\nSuccessfully installed GRUB-2 Gameboy Theme to ${OUTPUT_DIR}"

