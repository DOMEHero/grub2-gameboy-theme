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
      echo -e " ${COLOR_GREEN}${@/-s/}${COLOR_RESET}";;  # print success message
    "-e"|"--error")
      echo -e " ${COLOR_RED}${@/-e/}${COLOR_RESET}";;    # print error message
    "-w"|"--warning")
      echo -e " ${COLOR_YELLOW}${@/-w/}${COLOR_RESET}";;  # print warning message
    "-v"|"--verbose")
      echo -e " ${COLOR_BLUE}${@/-v/}${COLOR_RESET}";;     # print verbose message
	"-i"|"--info")
      echo -e " ${COLOR_RESET}${@/-i/}";;				  # print info message
    *)
    echo -e "$@"
    ;;
  esac
}

usage() {
cat << EOF

Usage: $0 [OPTION]...

OPTIONS:
  -t, --theme                 theme variant(s)          [earth-equation]                    (default is earth-equation)
  -s, --screen                screen resolution         [1920x1080|3440x1440]               (default is 3440x1440)
  -o, --output                install output directory
  -y, --yes                   install without asking again

  -v, --verbose               verbose output
  -h, --help                  show this help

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

THEME="earth-equation"
SCREEN="3440x1440"
OUTPUT_DIR=""
VERBOSE=false
ASK_AGAIN=true

# parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -t|--theme)
      THEME="$2"
      shift # past argument
      shift # past value
      ;;
    -s|--screen)
      SCREEN="$2"
      shift # past argument
      shift # past value
      ;;
    -o|--output)
      OUTPUT_DIR="$2"
      shift # past argument
	  shift # past value
      ;;
	-v|--verbose)
	  VERBOSE=true
	  shift # past argument
	  ;;
	-y|--yes)
	  ASK_AGAIN=false
	  shift # past argument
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
case ${THEME} in
	earth-equation)
		prompt -i "* Theme:\t${THEME}"
		;;
	*)
		prompt -e "Invalid theme: ${THEME}"
		usage
		exit 1
		;;
esac

case ${SCREEN} in
	3440x1440)
		prompt -i "* Screen:\t${SCREEN}"
		;;
	*)
		prompt -e "Screen resolution ${SCREEN} not supported!"
		usage
		exit 1
		;;
esac

if [ "$OUTPUT_DIR" != "" ]; then
	prompt -i "* Output:\t${OUTPUT_DIR}"
else
	prompt -e "Output directory (option -o) required!"
	usage
	exit 1
fi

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
# Main
#######################


prompt -s "Success"
prompt -e "Error"
prompt -w "Warning"
prompt -i "Info"


# cp assets/backgrounds/grub-gameboy-3440x1440.png tmp/background.png

# cp -a --no-preserve=ownership assets/icons/icons-3440x1440/*.png tmp/icons/

# cp -a --no-preserve=ownership assets/fonts/*.pf2 tmp/

# cp config/theme-3440x1440.txt tmp/theme.txt

