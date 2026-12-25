#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
  echo "Error: run this script as NOT root." >&2
  exit 1
fi

echo "Disable kmscon to easy run Xorg"
sudo ln -sf /usr/lib/systemd/system/getty@.service /etc/systemd/system/autovt@.service
sudo systemctl daemon-reload

PKGS=(
  git
  make
  firefox
  xclip
  xorg-x11-server-Xorg
  xorg-x11-server-common
  xorg-x11-xinit
)

echo "Installing required packages..."
sudo dnf --setopt=install_weak_deps=False install -y "${PKGS[@]}"

echo "Praparing ssh key..."
install -d -m 700 -o "$USER" -g "$USER" "$HOME/.ssh"
if [[ ! -f "$HOME/.ssh/id_ed25519" ]]; then
  su - "$USER" -c "ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_ed25519 -C '$USER@$(hostname)'"
fi

echo "Praparing .xinitrc ..."
cat >"$HOME/.xinitrc" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

xclip -selection clipboard < "$HOME/.ssh/id_ed25519.pub" || true
firefox https://github.com/settings/keys &
wait $!
touch /tmp/.user_init_done

if [[ -f "$HOME/.ssh/id_ed25519" && -f /tmp/.user_init_done ]]; then
  mkdir -p "$HOME/repos"
  if [[ ! -d "$HOME/repos/arch" ]]; then
    export GIT_SSH_COMMAND='ssh -o StrictHostKeyChecking=accept-new'
    git clone git@github.com:talkerbox/sys_init.git "$HOME/repos/sys_init"
    git clone git@github.com:talkerbox/sys_arch.git "$HOME/repos/sys_config"
  fi
fi
EOF

chmod 700 "$HOME/.xinitrc"

cat <<EOF

Prepared successfully.

Next steps:
1. Login under real tty console (not virtual).
3. Run:
   startx

What will happen:
- your public SSH key will be copied to clipboard
- Firefox will open GitHub SSH key settings (login to account and paste public ssh key).
- after Firefox closes, /tmp/.user_init_done will be created
- then the script will try to clone:
  git@github.com:talkerbox/sys_init.git
  git@github.com:talkerbox/sys_config.git
  into ~/repos/

EOF
