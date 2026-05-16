<div align="center">

# GRUB Gameboy
**A GRUB-2 Gameboy styled bootloader theme**

</div>

## Previews

todo


## Description

This project provides a convenient way to generate a gameboy themed GRUB-2 bootloader theme.

It comes with 7 different colored gameboy images that can be merged with any background.

In theory the installation script supports any screen resolution, but the project only comes with assets suitable for 1080p, 2k, 4k resolutions.


## Dependencies

- **ffmpeg**\
To merge images.
- **grub-mkfont**\
To create fonts usable by GRUB.
- **magick**\
To create/fill images with color.


## Installation

1. **Get this repository**
```bash
git clone --depth 1 https://codeberg.org/wast/grub2-gameboy-theme.git
```

2. **Run install script**
```bash
./install.sh <options>
```
```text
Usage: ./install.sh [OPTIONS]...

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
```

## Usage

One can either configure the theme with command line arguments or by providing a single config file.
Both ways provide the same options.


### Command line arguments

- **-b, --background (required)**\
Path to background image or a background color in format "#RRGGBB".
When providing a color, the script automatically generates a background image with this color.

- **-c, --color (required)**\
Color of the gameboy to use. Available colors are: blue, cyan, green, orange, red, violet and yellow.

- **-C, --content (default: #222744)**\
Color ("#RRGGBB") of the text and icons on the gameboy screen.

- **-s, --screen (required)**\
Screen resolution in format WxH, e.g. 1920x1080, 3440x1440,...
This resolution must match the resolution of the background image provided.

- **-o, --output (required)**\
Output directory. For real installations this would usually be something like "/boot/grub/themes/gameboy".

- **-y, --yes (default: no)**\
Usually the installation script prints out the configuration and asks again if it should proceed. This can be disabled by providing the -y flag, e.g. for automatic installs.

- **-d, --mkdir (default: no)**\
Flag to indicate if the output directory should be created if it does not exist yet.

- **-a, --assets (required)**\
Asset size to use, available: 1080p, 2k or 4k

- **-X, --xpos (required)**\
X position of gameboy. This can be either a predefined position (left, center, right) or an absolute pixel position. The script checks and throws an error if the position is invalid.

- **-Y, --ypos (default: vertical center)**\
Y position of gameboy. Defaults to the vertical center, but can be any absolute pixel position. The script checks and throws an error if the position is invalid.

- **-k, --keymap (default: #FFFFFF)**\
Color of the keymap binding info text below the gameboy.

- **-f, --file**\
Path to a file containing the configuration. See below for how this file has to look.
The position of this argument in the call is important, as every preceding argument will be overwritten, if the config file contains a value for it. But also every succeeding argument can overwrite the value in the config file. This allows for any mix of config file + command line arguments.


### Config file



## Test run with grub2-theme-preview


## Credits

