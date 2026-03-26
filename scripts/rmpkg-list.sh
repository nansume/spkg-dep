#!/bin/sh
# File: /sbin/rmpkg-list 0755 root:root
# Usage: PKGS=$(PKGS=${PKGS} rmpkg-list ${@})

export NL="$(printf '\n\t')"; NL=${NL%?}
export DBFILE="${ROOT_DIR%/}/var/db/pkgs.db"
PKGS=${PKGS}

getdbpkg() {
  while IFS= read -r DPKG; do
    test -n "${DPKG%%#*}" || continue
    for P in ${@}; do
      if test "x${P} ${ABI}" = "x${DPKG}"; then
        continue 2
      elif test "x${P} all" = "x${DPKG}"; then
        continue 2
      fi
    done
    test -n "${DPKG}" && DBLIST="${DBLIST:+${DBLIST}${NL}}${DPKG}"
  done < ${DBFILE}
  printf '%s\n' "${DBLIST}"
}

nousedeps() {
  local IFS=${NL}; local DPKG; local PABI; local FDEPS; local P=${1}

  for DPKG in ${DBLIST}; do
    IFS="$(printf '\n\t') "
    test -n "${DPKG}" || continue
    PABI=${DPKG##* }
    FDEPS="/etc/pkg.d/${DPKG% ${PABI}}.deps"
    test -s "${FDEPS}" || continue
    while IFS= read -r DPKG; do
      DPKG=${DPKG%%#*}
      DPKG="${DPKG#${DPKG%%[![:space:]]*}}"
      DPKG="${DPKG%${DPKG##*[![:space:]]}}"
      test -n "${DPKG}" || continue
      test "x${P} ${ABI}" != "x${DPKG} ${PABI}" || return
    done < ${FDEPS}
  done
}

cd ${PKG_DIR:=/pkg} && {

DBLIST=$(getdbpkg ${@}${PKGS:+ }${PKGS})

for P in '' ${PKGS}; do
  test -n "${P}" || PKGS=
  nousedeps ${P} && PKGS="${PKGS:+${PKGS} }${P}"
done
}

printf '%s\n' "${PKGS}"