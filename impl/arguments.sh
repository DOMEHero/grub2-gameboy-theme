#!/bin/bash

#######################
# Arguments
#######################

BACKGROUND_IMG=""
SCREEN_RES=""
SCREEN_WIDTH=""
SCREEN_HEIGHT=""
OUTPUT_DIR=""
VERBOSE=false
ASK_AGAIN=true
GB_COLOR=""
X_POS=""
Y_POS="center"
CREATE_OUTPUT_DIR=false
ASSETS=""
KEYMAP_COLOR="#ffffff"
CONTENT_COLOR="#222744"

#######################
# Helper functions
#######################

usage()
{
	cat << EOF

Usage: $0 [OPTIONS]...

OPTIONS:
  -b, --background    path to bg image, or bg color   /path/to/img.png or "#123456"
  -c, --color         gameboy color                   [blue|cyan|green|orange|red|violet|yellow]
  -C, --content       content color                   rgb color, e.g. "#123456", defaults to "#222744"
  -s, --screen        screen resolution               e.g. 1920x1080, 3440x1440,...
  -o, --output        install output directory
  -y, --yes           install without asking again    defaults to yes
  -d, --mkdir         create directory if nonexisting defaults to no
  -a, --assets        asset size to use               [1080p|2k|4k]
  -X, --xpos          X position of gameboy           predefined [left|center|right], or custom absolute position
  -Y, --ypos          Y position of gameboy           custom absolute position, defaults to vertical center
  -k, --keymap        keymap color                    rgb color, e.g. "#123456", defaults to "#FFFFFF"
  -f, --file          config file                     /path/to/file.conf

  -v, --verbose       verbose output
  -h, --help          show this help

EOF
}


parse_arguments()
{
	while [[ $# -gt 0 ]]; do
		case $1 in
		-b|--background)
			BACKGROUND_IMG="$2"
			shift # past argument
			shift # past value
			;;
		-c|--color)
			GB_COLOR="$2"
			shift
			shift
			;;
		-C|--content)
			CONTENT_COLOR="$2"
			shift
			shift
			;;
		-s|--screen)
			SCREEN_RES="$2"
			shift
			shift
			;;
		-o|--output)
			OUTPUT_DIR="$2"
			shift
			shift
			;;
		-a|--assets)
			ASSETS="$2"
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
			CREATE_OUTPUT_DIR=true
			shift
			;;
		-h|--help)
			usage
			exit 0
			;;
		-X|--xpos)
			X_POS="$2"
			shift
			shift
			;;
		-Y|--ypos)
			Y_POS="$2"
			shift
			shift
			;;
		-k|--keymap)
			KEYMAP_COLOR="$2"
			shift
			shift
			;;
		-f|--file)
			source $2
			shift
			shift
			;;
		-*|--*|*)
			echo "Unknown option $1"
			exit 1
			;;
		esac
	done
}

validate_arguments()
{
	local res_pattern='^[0-9]{3,5}x[0-9]{3,5}$'

	if [[ $SCREEN_RES =~ $res_pattern ]]; then
		SCREEN_WIDTH="${SCREEN_RES%x*}"
		SCREEN_HEIGHT="${SCREEN_RES#*x}"
	else
		prompt -e "Invalid screen resolution: \"${SCREEN_RES}\""
		prompt -e "must be in format: WIDTHxHEIGHT (e.g. 1920x1080, 3440x1440)"
		exit 1
	fi

	case ${ASSETS} in
		1080p) ;&
		2k) ;&
		4k)
			ASSETS_DIR="${BASE_DIR}/assets/${ASSETS}"
			source ${ASSETS_DIR}/assets.conf
			;;
		*)
			if [ -z "$ASSETS" ]; then
				prompt -e "Required asset size (option -a) missing!"
			else
				prompt -e "Asset size \"${ASSETS}\" not supported!"
			fi
			usage
			exit 1
			;;
	esac

	local rgb_pattern='^#[A-Fa-f0-9]{6}$'

	if [ -n "$BACKGROUND_IMG" ]; then
		if [[ ${BACKGROUND_IMG} =~ ${rgb_pattern} ]]; then
			BACKGROUND_COLOR=${BACKGROUND_IMG}
		elif [ -f "${BACKGROUND_IMG}" ]; then
			BACKGROUND_IMG_DIM=`file ${BACKGROUND_IMG} -b | grep -Eo "[[:digit:]]{4} *x *[[:digit:]]{4}" | tr -d '[:space:]'`
			BACKGROUND_IMG_WIDTH="${BACKGROUND_IMG_DIM%x*}"
			BACKGROUND_IMG_HEIGHT="${BACKGROUND_IMG_DIM#*x}"

			if [[ $SCREEN_WIDTH != $BACKGROUND_IMG_WIDTH || $SCREEN_HEIGHT != $BACKGROUND_IMG_HEIGHT ]]; then
				prompt -e "Background image dimensions (${BACKGROUND_IMG_DIM}) do not match screen resolution (${SCREEN_RES})"
				exit 1
			fi
		else
		  prompt -e "Background image \"${BACKGROUND_IMG}\" not found or incorrect color format!"
		  usage
		  exit 1
		fi
	else
		prompt -e "Required background image/color (option -b) missing!"
		usage
		exit 1
	fi

	if [ -n "$OUTPUT_DIR" ]; then
		if [ ! -d "${OUTPUT_DIR}" ]; then
			if [ "${CREATE_OUTPUT_DIR}" == "true" ]; then
				prompt -i "Creating output directory ${OUTPUT_DIR}"
				mkdir ${OUTPUT_DIR}
			else
				prompt -w "Output directory \"${OUTPUT_DIR}\" does not exist!"
				read -p "Do you want to create it? (y/n) " yn

				case $yn in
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
		prompt -e "Required output directory (option -o) missing!"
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
			GB_IMAGE_DIM=`file ${GB_IMAGE} -b | grep -Eo "[[:digit:]]+ *x *[[:digit:]]+" | tr -d '[:space:]'`
			GB_IMAGE_WIDTH="${GB_IMAGE_DIM%x*}"
			GB_IMAGE_HEIGHT="${GB_IMAGE_DIM#*x}"
			;;
		*)
			prompt -e "Gameboy color \"${GB_COLOR}\" not supported!"
			usage
			exit 1
			;;
	esac

	local num_regex="^[0-9]{1,5}$"

	case ${X_POS} in
		left)
			X_POS=$(( ($SCREEN_WIDTH * 1 / 3) - (${GB_IMAGE_WIDTH} / 2) ))
			;;
		center)
			X_POS=$(( (${SCREEN_WIDTH} - ${GB_IMAGE_WIDTH}) / 2 ))
			;;
		right)
			X_POS=$(( ($SCREEN_WIDTH * 2 / 3) - (${GB_IMAGE_WIDTH} / 2) ))
			;;
		*)
			if [[ ! $X_POS =~ $num_regex ]]; then
				prompt -e "Custom X position of gameboy (option -X) must be a number: \"${X_POS}\""
				usage
				exit 1
			fi
			;;
	esac

	# check if x_pos + gameboy-width > screen-width
	if (( X_POS + GB_IMAGE_WIDTH > SCREEN_WIDTH )); then
		prompt -e "Gameboy does not fit on screen with the x position being: ${X_POS}"
		prompt -e "${X_POS} + ${GB_IMAGE_WIDTH} (gameboy width) > ${SCREEN_WIDTH} (screen width)"
		exit 1
	fi

	case ${Y_POS} in
		center)
			Y_POS=$(( (${SCREEN_HEIGHT} - ${GB_IMAGE_HEIGHT}) / 2 ))
			;;
		*)
			if [[ ! $Y_POS =~ $num_regex ]]; then
				prompt -e "Custom Y position of gameboy (option -Y) must be a number: \"${Y_POS}\""
				usage
				exit 1
			fi
			;;
	esac

	# check if y_pos + gameboy-height > screen-height
	if (( Y_POS + GB_IMAGE_HEIGHT > SCREEN_HEIGHT )); then
		prompt -e "Gameboy does not fit on screen with the y position being: ${Y_POS}"
		prompt -e "${Y_POS} + ${GB_IMAGE_HEIGHT} (gameboy height) > ${SCREEN_HEIGHT} (screen height)"
		exit 1
	fi

	if [[ ! ${KEYMAP_COLOR} =~ ${rgb_pattern} ]]; then
		prompt -e "Invalid format for keymap color (option -k), expecting #RRGGBB"
		exit 1
	fi

	if [[ ! ${CONTENT_COLOR} =~ ${rgb_pattern} ]]; then
		prompt -e "Invalid format for content color (option -C), expecting #RRGGBB"
		exit 1
	fi
}

