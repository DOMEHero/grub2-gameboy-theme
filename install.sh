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
prompt -i "\t* Background:\t\t${BACKGROUND_IMG}"
prompt -i "\t* Asset size:\t\t${ASSETS}"
prompt -i "\t* Gameboy color:\t${GB_COLOR}"
prompt -i "\t* Gameboy position:\t${X_POS}|${Y_POS}"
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

ffmpeg -i ${BACKGROUND_IMG} \
       -i ${GB_IMAGE} \
       -y \
       -filter_complex "overlay=x=${X_POS}:y=${Y_POS}" \
       -v 24 \
       -update true \
       ${OUTPUT_DIR}/background.png


#######################
# Generate fonts
#######################

for size in ${FONT_SIZES}; do
    prompt -v "mkfont: Pokemon GB ${size}"
    grub-mkfont -o ${OUTPUT_DIR}/pokemon-gb-${size}.pf2 -s ${size} ./assets/fonts/PokemonGb-RAeo.ttf
done

echo ""


#######################
# Copy icons
#######################

prompt -v "Copying ${ASSETS} icons..."
cp -r --no-preserve=ownership ${ASSETS_DIR}/icons ${OUTPUT_DIR}

prompt -v "Copying remaining ${ASSETS} assets..."
cp --no-preserve=ownership ${ASSETS_DIR}/select* ${OUTPUT_DIR}

# for now
exit 0

#######################
# Configure theme.txt
#######################

if [[ "${ALIGNMENT}" == "left" ]]; then
    SCREEN_X=820
    PROGRESS_BAR_X=830
    KEYMAP_X=400
elif [[ "${ALIGNMENT}" == "right" ]]; then
    SCREEN_X=1970
    PROGRESS_BAR_X=1980
    KEYMAP_X=1550
else # center
    SCREEN_X=1390
    PROGRESS_BAR_X=1400
    KEYMAP_X=970
fi

prompt -v "Gameboy screen at X:\t\t${SCREEN_X}"
prompt -v "Gameboy progress bar at X:\t${PROGRESS_BAR_X}"
prompt -v "Keymap description at X:\t${KEYMAP_X}"

sed -e "s/@SCREEN_X@/${SCREEN_X}/g" \
    -e "s/@PROGRESS_BAR_X@/${PROGRESS_BAR_X}/g" \
    -e "s/@KEYMAP_X@/${KEYMAP_X}/g" \
    ./config/theme-${SCREEN}.txt.in > ${OUTPUT_DIR}/theme.txt


#######################
# Done
#######################

prompt -s "Successfully installed GRUB-2 Gameboy Theme to ${OUTPUT_DIR}"

