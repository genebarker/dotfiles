#!/bin/bash

# Gmail first, paper mail (VirtualPostMail) on the second tap

# Safari web apps all run as "Web App", so check the display name
FRONTAPP=$(osascript -e 'tell application "System Events" to get displayed name of first process whose frontmost is true')

if [ "$FRONTAPP" = "Gmail" ]; then
  ~/dotfiles/karabiner/open-rsvd-safari-window.sh my.virtualpostmail.com
else
  open ~/Applications/Gmail.app
fi
