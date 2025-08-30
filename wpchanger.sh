#!/bin/bash

# set -euo pipefail
## for some reason including pipefial makes the script stop after the first step of writing temp.xml

## Script to download the Bing image of the day
## By Vamsi Kodali on 2016-10-15
## Inspiration and base URL info: https://github.com/UtkarshGpta/bing-desktop-wallpaper-changer

## DESCRIPTION
## Downloads wallpaper image from bing.com and saves to a folder
## Uses imagemagick to write caption to the image
## Deletes all previous wallpapers except for the latest one

## USAGE
## Run script once or twice every day using cron
## In KDE, set Wallpaper to "Slideshow" mode and point to the folder


## REVISIONS
## 2016-12-29: replaced edirect/xtract commands for xml parsing with grep/sed
## 2023-03-27: added plasma-apply-wallpaperimage command
##             and changed code that deletes old files
## 2023-03-28: plasma-apply-wallpaperimage does not work well; replaced it with
##             code from https://superuser.com/a/1332325/589673



today=$(date +%Y-%m-%d-%H%M%S)
folder='/home/vamsi/Pictures/BingWallpapers'
## fetch xml file that contains the link to the Wallpaper
## extract link and caption
echo -e "$(date) Fetching xml and extracting caption..."
wget -q "http://www.bing.com/HPImageArchive.aspx?format=xml&idx=0&n=1&mkt=en-US" --output-document=temp.xml
urlBase=$(grep -o "<urlBase>.*</urlBase>" temp.xml | sed 's/urlBase//g; s/<[/>]*//g')
caption=$(grep -o "<copyright>.*</copyright>" temp.xml | sed 's/copyright//g; s/<[/>]*//g')

echo -e "$(date) Fetching wallpaper..."
## construct final url for the image file and write to a file
urlFinal="www.bing.com/${urlBase}_1920x1080.jpg"
filename="${folder}/${today}.jpg"
wget -q $urlFinal --output-document=$filename

echo -e "$(date) Writing caption to wallpaper..."
## write caption text on the image using imagemagick; \ followed by one space before and after $caption adds padding to the caption box
convert $filename -fill white -undercolor '#00000080' -gravity NorthEast -pointsize 16 -annotate +10+10 "\ $caption\ " $filename

# plasma-apply-wallpaperimage $filename
echo -e "$(date) Setting wallpaper..."
## set desktop wallpapers
# qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
#     var allDesktops = desktops();
#     print (allDesktops);
#     for (i=0;i<allDesktops.length;i++) {{
#         d = allDesktops[i];
#         d.wallpaperPlugin = 'org.kde.image';
#         d.currentConfigGroup = Array('Wallpaper',
#                                      'org.kde.image',
#                                      'General');
#         d.writeConfig('Image', 'file://${filename}')
#     }}
# "

# plasma-apply-wallpaperimage $filename 

# echo -e "$(date) Setting lockscreen..."
# ## set lock-screen wallpaper
# FF="$HOME/.config/kscreenlockerrc"
# if [[ -f "${FF}" ]]; then
#     sed -i "s|Image=.*|Image=$filename|" $FF
#     sed -i "s|PreviewImage=.*|PreviewImage=$filename|" $FF
# fi

# /home/vamsi/Pictures/ksetwallpaper/ksetwallpaper.py -l -f $filename


## delete all .jpg files except for the latest one.
echo -e "$(date) Deleting old wallpapers..."
# ls -t1 /home/vamsi/Pictures/BingWallpapers/20*.jpg | tail -n +2 | while read -r line; do rm -f $line ; done
find ${folder} -type f -not -name "${today}.jpg" -delete
