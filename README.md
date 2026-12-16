# These are my dotfiles :)

### What are they?

They include a hyprland setup with quickshell, alacritty, zed and a background. It's already "riced" so you don't have to configure it yourself.

### Dependencies

git, base-devel (for cloning the repo)  
hyprland (for the dotfiles)  
quickshell (for the bar and launcher)  
impala, btop and bluetui (these are toggled when clicking on parts of the bar)  
swaybg (wallpaper)  
alacritty (terminal)  
otf-monaspace-nerd  | This isn't needed you can use any other nerdfont but then youll have  to change it in the alacritty.toml under ~/.config/alacritty/alacritty.toml  
  
Recommended:  
zed (code editor but you can also use something like neovim or vim, both are more lightweight and really nice)  
xdg-desktop-portal-hyprland (is needed by some applications to open specific windows)  
brightnessctl (only needed if you're on a laptop)  

### How to install?

You need to either use the installer by running:  
  
git clone https://github.com/DerkurzeTyp/installer  
  
and then do bash installer.sh (I highly recommend to edit the installer BEFORE running it: this will reduce bloat and stop the installer from doing things you don't want it to do)  
  
OR

running git clone https://github.com/DerkurzeTyp/.config  

and then moving, deleting and editing everything by yourself. Reminder that this also requires you to install ALL dependencies by yourself.  
