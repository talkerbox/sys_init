# [Fedora workstation] minimal system configuration

As basic user preparation has been done by Fedora installation process, just run this commands under you user session (not root!).

## Get and run initial system script from the public repo
```bash
cd /tmp/
wget https://raw.githubusercontent.com/talkerbox/sys_init/refs/heads/main/fedora/workstation/init.sh
chmod +x /tmp/init.sh
./init.sh
