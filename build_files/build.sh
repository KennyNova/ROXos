#!/usr/bin/bash
# Runs inside the image build. Everything here ends up in every ROXos install.
set -ouex pipefail

### Files: theme, wallpaper, helper CLI, config drop-ins
cp -a /ctx/system_files/. /
chmod +x /usr/bin/roxos

### Packages
# VS Code (Microsoft repo, disabled again after install so it doesn't slow updates)
rpm --import https://packages.microsoft.com/keys/microsoft.asc
cat > /etc/yum.repos.d/vscode.repo <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF

# fedora-multimedia: Bazzite's codec repo, so mpv-libs matches its ffmpeg
dnf5 install -y --enable-repo='fedora-multimedia*' \
    code \
    gh \
    nodejs \
    nodejs-npm \
    podman-compose \
    konsole \
    rsms-inter-fonts \
    jetbrains-mono-fonts-all \
    python3-websockets \
    qt6-qtwebsockets \
    qt6-qtwebchannel \
    qt6-qtwebengine \
    mpv-libs

sed -i 's/^enabled=1/enabled=0/' /etc/yum.repos.d/vscode.repo

### Desktop defaults for new users (existing users run `roxos theme`)
kwriteconfig6 --file /etc/xdg/kdeglobals --group KDE --key LookAndFeelPackage org.roxos.desktop
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key ColorScheme ROXos
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key font "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key menuFont "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key toolBarFont "Inter,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key fixed "JetBrains Mono,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file /etc/xdg/kdeglobals --group WM --key activeFont "Inter,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file /etc/xdg/kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft XIA
kwriteconfig6 --file /etc/xdg/kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight ""

# Fedora's KDE profile can override /etc/xdg, so point it at ROXos too
for f in /usr/share/kde-settings/kde-profile/default/xdg/kdeglobals; do
    [ -f "$f" ] && kwriteconfig6 --file "$f" --group KDE --key LookAndFeelPackage org.roxos.desktop
done

### Branding
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="ROXos"/' /usr/lib/os-release

dnf5 clean all
