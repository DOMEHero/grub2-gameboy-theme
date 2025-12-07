#!/bin/bash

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


#######################
# Helper functions
#######################

prompt()
{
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

