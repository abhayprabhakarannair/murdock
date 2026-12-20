# /home links to /var/home, and terminals opened by Konsole or Dolphin start in
# the resolved /var/home path. Move to the /home path so the prompt shows ~.
case $PWD in
    /var/home/*) [ -d "/home/${PWD#/var/home/}" ] && cd "/home/${PWD#/var/home/}" ;;
esac
