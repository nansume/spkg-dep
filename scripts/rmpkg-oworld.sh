#!/bin/sh
# File: /sbin/rmpkg-oworld 0755 root:root
# Usage: rmpkg-oworld ${@}
# Description: del pkg deinstall into <world> list.

NL="$(printf '\n\t')"; NL=${NL%?}
PKGS=${@}
ROOT_DIR=${ROOT_DIR:=/}
INSDB="${ROOT_DIR%/}/var/lib/spkg/world"

cd ${PKG_DIR:=/pkg} &&

for PKG in ${PKGS}; do
  sed -e "s|^${PKG}$||;/^$/d" -i ${INSDB}  # no-posix,compat-busybox
done
