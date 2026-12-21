# Alucard OS

Gothic desktop for CachyOS and Arch · Niri + Quickshell · Майсир

Install Niri, Quickshell, Kitty, Python, Git and DejaVu fonts first. NetworkManager, BlueZ tools, swaylock and WirePlumber enable optional controls.

```sh
git clone --depth 1 -b alucard-os https://github.com/mays1r/AlykardOS-Dotfiles.git
cd AlykardOS-Dotfiles
./install.sh --create
```

Run from your regular account. Select **alykard → Niri (Alucard OS)** at login. A dedicated account is created only if missing. Your previous desktop stays available.

**Super+S** settings · **Super+Return** terminal · **Ctrl+Esc** Start · **Super+Shift+E** sign out

```sh
alucard theme claymore
alucard demo
alucard update
```

Open the theme gallery with **Super+T** or `alucard themes`. From your regular account, `./install.sh --status` checks the dedicated installation.

Choose **Hellsing**, **Berserk** or **Claymore** with Super+S or `alucard theme berserk`. Wallpaper, panel and Halo switch live. Open a new Kitty window with Super+Return for the matching terminal. The saved theme appears after sign-in, on sign-out and before confirmed shutdown from Start. The system greeter and boot splash stay unchanged.

### Qt previews

Hellsing, Claymore and Berserk. Rendered with sample data using the desktop components.

![Hellsing](docs/blood.png)
![Claymore](docs/steel.png)
![Berserk](docs/eclipse.png)
