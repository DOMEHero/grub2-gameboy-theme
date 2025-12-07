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
ALIGNMENT=""
CREATE_OUTPUT_DIR=false
ASSETS=""

#######################
# Helper functions
#######################

usage()
{
	cat << EOF

Usage: $0 [OPTIONS]...

OPTIONS:
  -b, --background    background image (must be located in assets/<screen>/backgrounds/)
  -c, --color         gameboy color                   [blue|cyan|green|orange|red|violet|yellow]
  -s, --screen        screen resolution               e.g. 1920x1080, 3440x1440,...
  -a, --align         gameboy horiziontal alignment   [left|center|right]
  -o, --output        install output directory
  -y, --yes           install without asking again
  -d, --mkdir         make directory if it does not exist
  -a, --assets        asset size to use               [1080p|2k|4k]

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
			ASSETS_DIR="./assets/${ASSETS}"
			;;
		*)
			if [ -z "$ASSETS" ]; then
				prompt -e "Asset size (option -a) not provided, but is required!"
			else
				prompt -e "Asset size \"${ASSETS}\" not supported!"
			fi
			usage
			exit 1
			;;
	esac

	if [ -n "$BACKGROUND_IMG" ]; then
		if [ ! -f "${BACKGROUND_IMG}" ]; then
		  prompt -e "Background image \"${BACKGROUND_IMG}\" not found!"
		  usage
		  exit 1
		fi
	else
		prompt -e "Background image (option -b) not provided, but is required!"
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
		prompt -e "Output directory (option -o) not provided, but is required!"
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
}

