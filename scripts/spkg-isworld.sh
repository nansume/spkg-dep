#!/bin/sh
# File: /sbin/spkg-isworld 0755 root:root
# Usage: PKGS=$(spkg-isworld ${PKGS})
# Description: if it's <world> list, then remove <pkg> in list.

NL="$(printf '\n\t')"; NL=${NL%?}
PKGS=${@}
ROOT_DIR=${ROOT_DIR:=/}
INSDB="${ROOT_DIR%/}/var/lib/spkg/world"
WLIST=
WPKG=
P=

for P in ${PKGS}; do
  while IFS= read -r WPKG; do
    test -n "${WPKG%%#*}" || continue
    if test "x${P}" = "x${WPKG}"; then
      continue 2
    fi
  done < ${INSDB}
  test -n "${P}" && WLIST=${WLIST}${WLIST:+ }${P}
done

printf '%s\n' "${WLIST}"
