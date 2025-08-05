#!/bin/sh

VERSION="v0.0.0.1"

# exit on any failure
set -e


#######################
# Colors
#######################

COLOR_RESET="\033[0m"
COLOR_CYAN="\033[0;36m"
COLOR_GREEN="\033[0;32m"
COLOR_RED="\033[0;31m"
COLOR_YELLOW="\033[0;33m"
COLOR_BLUE="\033[0;34m"
COLOR_PURPLE="\033[0;35m"
# b_CDEF=" \033[1;37m"                                # bold default color
# b_CCIN=" \033[1;36m"                                # bold info color
# b_CGSC=" \033[1;32m"                                # bold success color
# b_CRER=" \033[1;31m"                                # bold error color
# b_CWAR=" \033[1;33m"                                # bold warning color


#######################
# Helper functions
#######################

prompt () {
  case ${1} in
    "-s"|"--success")
      echo -e "${COLOR_GREEN}${@/-s/}${COLOR_RESET}";;
    "-e"|"--error")
      echo -e "${COLOR_RED}${@/-e/}${COLOR_RESET}";;
    "-w"|"--warning")
      echo -e "${COLOR_YELLOW}${@/-w/}${COLOR_RESET}";;
    "-v"|"--verbose")
      if [[ ${VERBOSE} == "true" ]]; then
        echo -e "${COLOR_RESET}${@/-v/}"
      fi
      ;;
    "-i"|"--info")
      echo -e "${COLOR_RESET}${@/-i/}";;
    *)
    echo -e "$@"
    ;;
  esac
}

usage() {
cat << EOF

Usage: $0 [OPTIONS]...

OPTIONS:
  -b, --background    background image (must be located in assets/<screen>/backgrounds/)
  -c, --color         gameboy color                   [blue|cyan|green|orange|red|violet|yellow]
  -s, --screen        screen resolution               [1920x1080|3440x1440]
  -a, --align         gameboy horiziontal alignment   [left|center|right]
  -o, --output        install output directory
  -y, --yes           install without asking again
  -d, --mkdir         make directory if it does not exist

  -v, --verbose       verbose output
  -h, --help          show this help

EOF
}


#######################
# Greeting
#######################

echo -e "${COLOR_PURPLE}"
echo "#################################################"
echo "# GRUB-2 Bootloader GameBoy Theme"
echo "# Install script"
echo "# Version: $VERSION"
echo "#################################################"
echo -e "${COLOR_RESET}"


#######################
# Arguments
#######################

BACKGROUND=""
SCREEN=""
OUTPUT_DIR=""
VERBOSE=false
ASK_AGAIN=true
GB_COLOR=""
ALIGNMENT=""
MKDIR=false

# parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -b|--background)
      BACKGROUND="$2"
      shift # past argument
      shift # past value
      ;;
    -c|--color)
      GB_COLOR="$2"
      shift
      shift
      ;;
    -s|--screen)
      SCREEN="$2"
      shift
      shift
      ;;
    -o|--output)
      OUTPUT_DIR="$2"
      shift
      shift
      ;;
    -a|--align)
      ALIGNMENT="$2"
      shift
      shift
      ;;
    -v|--verbose)
      VERBOSE=true
      shift
      ;;
    -y|--yes)
      ASK_AGAIN=false
      shift
      ;;
    -d|--mkdir)
      MKDIR=true
      shift
      ;;
    -h|--help)
      usage
      exit 1
      ;;
    -*|--*|*)
      echo "Unknown option $1"
      exit 1
      ;;
  esac
done

# validate arguments

case ${SCREEN} in
	3440x1440)
		ASSETS_DIR="./assets/${SCREEN}"
		;;
	*)
		prompt -e "Screen resolution \"${SCREEN}\" not supported!"
		usage
		exit 1
		;;
esac

if [ "$BACKGROUND" != "" ]; then
	if [ -f "./assets/${SCREEN}/backgrounds/${BACKGROUND}.png" ]; then
	  BACKGROUND_IMAGE="${ASSETS_DIR}/backgrounds/${BACKGROUND}.png"
	else
	  prompt -e "Background image \"${BACKGROUND}.png\" not found in assets/${SCREEN}/backgrounds/!"
	  exit 1
	fi
else
	prompt -e "Background image (option -b) required!"
	usage
	exit 1
fi


if [ "$OUTPUT_DIR" != "" ]; then

	if [ ! -d "${OUTPUT_DIR}" ]; then
	    if [ "${MKDIR}" == "true" ]; then
	      prompt -v "Creating output directory ${OUTPUT_DIR}"
	      mkdir ${OUTPUT_DIR}
	    else
	      prompt -w "Output directory \"${OUTPUT_DIR}\" does not exist!"
              read -p "Do you want to create it? (y/n) " yn

	      case $yn n
	          y)
		      prompt -v "Creating output directory ${OUTPUT_DIR}"
	              mkdir ${OUTPUT_DIR}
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
	fi
else
	prompt -e "Output directory (option -o) required!"
	usage
	exit 1
fi

case ${GB_COLOR} in
	blue) ;&
	cyan) ;&
	green) ;&
	orange) ;&
	red) ;&
	violet) ;&
	yellow)
		GB_IMAGE="${ASSETS_DIR}/gameboy/gameboy-${GB_COLOR}.png"
		;;
	*)
		prompt -e "Gameboy color \"${GB_COLOR}\" not supported!"
		usage
		exit 1
		;;
esac

case ${ALIGNMENT} in
	left) ;&
	center) ;&
	right) ;;
	*)
		prompt -e "Gameboy alignment \"${ALIGNMENT}\" not supported!"
		usage
		exit 1
		;;
esac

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

SCREEN_WIDTH="${SCREEN%x*}"
SCREEN_HEIGHT="${SCREEN#*x}"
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

