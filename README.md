<div align="center">

# GRUB Gameboy
**A GRUB-2 Gameboy styled bootloader theme**

</div>

## Previews

<div align="center">
  <img src="previews/blue_bg_green_gb.png" alt="Preview 1" width="500" height="280" style="border: 2px solid #f3d9d9ff; border-radius: 10px; box-shadow: 0 4px 12px rgba(232, 48, 48, 0.4); margin: 5px;">
  <img src="previews/patrick_bg_violet_gb.png" alt="Preview 2" width="500" height="280" style="border: 2px solid #f3d9d9ff; border-radius: 10px; box-shadow: 0 4px 12px rgba(232, 48, 48, 0.4); margin: 5px;">
  <br>
  <img src="previews/pixel_bg_yellow_gb.png" alt="Preview 3" width="500" height="280" style="border: 2px solid #f3d9d9ff; border-radius: 10px; box-shadow: 0 4px 12px rgba(232, 48, 48, 0.4); margin: 5px;">
  <img src="previews/batman_bg_red_gb.png" alt="Preview 4" width="500" height="280" style="border: 2px solid #f3d9d9ff; border-radius: 10px; box-shadow: 0 4px 12px rgba(232, 48, 48, 0.4); margin: 5px;">
</div>


## Description

This project provides a convenient way to generate a gameboy themed GRUB-2 bootloader theme.

It comes with 7 different colored gameboy images that can be merged with any background.

In theory the installation script supports any screen resolution, but the project only comes with assets suitable for 1080p, 2k, 4k resolutions.


## Dependencies

- **ffmpeg**\
To merge images.
- **grub-mkfont or grub2-mkfont**\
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

# e.g. directly into /boot/grub/themes directory, requires sudo to run
sudo ./install.sh -b /path/to/background.png -s 1920x1080 -a 1080p -c orange -X center -Y center -d -o /boot/grub/themes/gameboy

# or run without sudo and generate into a temporary directory and copy the result manually
./install.sh -b /path/to/background.png -s 1920x1080 -a 1080p -c orange -X center -Y center -d -o /tmp/gameboy
sudo cp -r /tmp/gameboy /boot/grub/themes/
```

3. **Update GRUB**
- Set **GRUB_THEME** in /etc/default/grub\
  e.g.
  ```bash
  GRUB_THEME="/boot/grub/themes/gameboy/theme.txt"
  ```
- Update GRUB
  ```bash
  sudo update-grub
  # or
  sudo grub-mkconfig -o /boot/grub/grub.cfg
  ```

## Usage

One can either configure the theme with command line arguments or by providing a single config file.
Both ways provide the same options.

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

Instead of providing everything as single arguments, one can also provide a path (-f option) to a file containing all the configurations.\
This file gets sourced by the main script and each entry corresponds to an argument described above.

```bash
# -b, --background
BACKGROUND_IMG="#ff0000"

# -s, --screen
SCREEN_RES="1920x1080"

# -o, --output
OUTPUT_DIR="./test"

# -c, --color
GB_COLOR="orange"

# -X, --xpos
X_POS="center"

# -Y, --ypos
Y_POS="center"

# -a, --assets
ASSETS="1080p"

# -k, --keymap
KEYMAP_COLOR="#ffffff"

# -C, --content
CONTENT_COLOR="#222744"

# -v, --verbose
VERBOSE=true
```

## Test run with grub2-theme-preview

To test and try out different configurations one can use the amazing [grub2-theme-preview](https://github.com/hartwork/grub2-theme-preview) utility.

e.g.
```bash
./install.sh -b /path/to/background.png -s 1920x1080 -a 1080p -c orange -X center -Y center -o /tmp/test-theme

pipx run grub2-theme-preview --grub-cfg /boot/grub/grub.cfg --resolution 1920x1080 /tmp/test-theme/
```

## Credits

### Inspiration
- [vinceliuice/grub2-themes](https://github.com/vinceliuice/grub2-themes)
- [nobreDaniel/dotfile](https://github.com/nobreDaniel/dotfile)
- [Patato777/dotfiles](https://github.com/Patato777/dotfiles/tree/main/grub)

### Assets
- Font: [Pokemon GB Font](https://www.fontspace.com/pokemon-gb-font-f9621) by Jackster
- Icons: [vinceliuice/grub2-themes](https://github.com/vinceliuice/grub2-themes)
- Gameboy image: ChatGPT
- Background images: [HDQWalls](https://hdqwalls.com/)

### Utilities
- [grub2-theme-preview](https://github.com/hartwork/grub2-theme-preview)

