#!/data/data/com.termux/files/usr/bin/bash

set -e

echo
echo "======================================"
echo "       INSTALADOR ARCH LINUX"
echo "======================================"
echo

echo "[1/6] Atualizando Termux..."
pkg update -y

echo
echo "[2/6] Ativando repositório X11..."
pkg install x11-repo -y

echo
echo "[3/6] Atualizando lista de pacotes..."
pkg update -y

echo
echo "[4/6] Instalando dependências..."
pkg install pulseaudio termux-x11-nightly proot-distro -y

echo
echo "[5/6] Instalando Arch Linux..."
proot-distro install danhunsaker/archlinuxarm:20260517

echo
echo "[6/6] Configurando Arch Linux..."

proot-distro login archlinuxarm -- bash -c '
set -e

sed -i "s/^#DownloadUser = alpm/DownloadUser = alpm/" /etc/pacman.conf

mv /usr/bin/pacman /usr/bin/pacman-real

cat > /usr/bin/pacman <<'"'"'EOF'"'"'
#!/bin/bash
/usr/bin/pacman-real --disable-sandbox "$@"
EOF

chmod +x /usr/bin/pacman

pacman -Sy
echo -e "1\ny" | pacman -Syu

pacman -S --needed --noconfirm xfce4
pacman -S --noconfirm sudo

useradd -m -G wheel Snowyy
echo "Snowyy:10109999aa" | chpasswd

sed -i "/^root ALL=(ALL:ALL) ALL$/a Snowyy ALL=(ALL:ALL) ALL" /etc/sudoers
'

echo
echo "Criando comando iniciar-arch..."

cat > "$PREFIX/bin/iniciar-arch" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash

pkill -f 'termux.x11' 2>/dev/null || true

termux-x11 :0 &
sleep 2

proot-distro login archlinuxarm --shared-tmp --user Snowyy -- bash -c '
export DISPLAY=:0
GLYCIN_DISABLE_SANDBOX=i-know-the-risks dbus-run-session -- startxfce4
'
EOF

chmod +x "$PREFIX/bin/iniciar-arch"

echo
echo "======================================"
echo "       INSTALACAO CONCLUIDA!"
echo "======================================"
echo
echo "Iniciando Arch Linux com XFCE..."

iniciar-arch
