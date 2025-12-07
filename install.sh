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
prompt -i "* Screen:\t\t${SCREEN}"
prompt -i "* Background:\t\t${BACKGROUND}.png"
prompt -i "* Gameboy alignment:\t${ALIGNMENT}"
prompt -i "* Gameboy color:\t${GB_COLOR}"
prompt -i "* Output:\t\t${OUTPUT_DIR}"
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


GB_IMAGE_DIM=`file ${GB_IMAGE} -b | grep -Eo "[[:digit:]]+ *x *[[:digit:]]+" | tr -d '[:space:]'`
GB_WIDTH="${GB_IMAGE_DIM%x*}"
GB_HEIGHT="${GB_IMAGE_DIM#*x}"
GB_OFFSET_Y=$(( (${SCREEN_HEIGHT} - ${GB_HEIGHT}) / 2 )) # center vertically

# horizontal center of gameboy at 1/3, 2/3, or 1/2 of screen width
if [[ "$ALIGNMENT" == "left" ]]; then
  GB_OFFSET_X=$(( ($SCREEN_WIDTH * 1 / 3) - (${GB_WIDTH} / 2) ))
elif [[ "$ALIGNMENT" == "right" ]]; then
  GB_OFFSET_X=$(( ($SCREEN_WIDTH * 2 / 3) - (${GB_WIDTH} / 2) ))
else # center
  GB_OFFSET_X=$(( ($SCREEN_WIDTH - $GB_WIDTH) / 2 ))
fi

prompt -v "Background image:\t${BACKGROUND_IMAGE}"
prompt -v "Gameboy image:\t\t${GB_IMAGE} (${GB_WIDTH}x${GB_HEIGHT})"
prompt -v "Gameboy image offset:\t${GB_OFFSET_X}|${GB_OFFSET_Y}"

ffmpeg -i ${BACKGROUND_IMAGE} \
       -i ${GB_IMAGE} \
       -y \
       -filter_complex "overlay=x=${GB_OFFSET_X}:y=${GB_OFFSET_Y}" \
       -v 24 \
       -update true \
       ${OUTPUT_DIR}/background.png


#######################
# Generate fonts
#######################

if [[ "$SCREEN" == "3440x1440" ]]; then
    FONT_SIZES="16 18 20 26"
fi

for size in ${FONT_SIZES}; do
    prompt -v "mkfont: Pokemon GB ${size}"
    grub-mkfont -o ${OUTPUT_DIR}/pokemon-gb-${size}.pf2 -s ${size} ./assets/fonts/PokemonGb-RAeo.ttf
done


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
# Copy icons
#######################

prompt -v "Copying icons..."
cp -r --no-preserve=ownership ${ASSETS_DIR}/icons ${OUTPUT_DIR}

prompt -v "Copying remaining assets..."
cp --no-preserve=ownership ${ASSETS_DIR}/select* ${OUTPUT_DIR}


#######################
# Done
#######################

prompt -s "Successfully installed GRUB-2 Gameboy Theme to ${OUTPUT_DIR}"

