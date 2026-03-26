#!/bin/sh
# File: /sbin/rmpkg 0755 root:root
# Copyright (C) 2022-2025 Artjom Slepnjov, Shellgen
# License GPLv3: GNU GPL version 3 only
# http://www.gnu.org/licenses/gpl-3.0.html


IFS="$(printf '\n\t')"; IFS=${IFS%?}
OLDPWD=${OLDPWD} ROOT_DIR=${ROOT_DIR:=/} DBFILE=
ABI=${ABI} PKG_DIR=${PKG_DIR} PKG= N= X= FN= CPN= PABI= TMPFILE=
: ${ABI:=x32} ${PKG_DIR:=/pkg} ${ROOT_DIR:=/}

ZCOMP='gunzip' DBFILE="${ROOT_DIR%/}/var/db/pkgs.db"

#test -n ${BASH_VERSION} -a $(type -t rm) != builtin &&
#for X in /lib*/bash/*; do test -x ${X} && enable -f ${X} ${X##*/}; done

#mktemp -t ${DBFILE##*/} -v TMPFILE >/dev/null
TMPFILE=$(mktemp)
cd ${ROOT_DIR}

for PKG in ${@}; do
  PKGS="${PKGS:+${PKGS}${IFS}}${PKG_DIR}/${PKG}_*[0-9]*_${ABI}.c[glx]z"
  PKGS="${PKGS:+${PKGS}${IFS}}${PKG_DIR}/${PKG}_*[0-9]*_all.c[glx]z"
done

for PKG in ${PKGS}; do
  test -e "${PKG}" || continue
  FN="${PKG#${PKG%/*/*}/}"; CPN=${FN%%_*}; PABI="${PKG#${PKG%_*}_}"; PABI=${PABI%.*}

  #check-pkg `${CPN} ${PABI}` >/dev/null || continue
  case ${PKG} in
    *'.cxz'|*'.cpio.xz') ZCOMP='unxz'
    ;;
    *'.clz'|*'.clzo'|*'.cpio.lzo') ZCOMP='lzop'
    ;;
    *'.cgz'|*'.cpio.gz') ZCOMP='gunzip'
    ;;
  esac
  set -- "$(${ZCOMP} -dc ${PKG} | cpio -t 2> /dev/null)"

  set -- "${*}"
  EXITCODE='1'
  while test -n "${1}"; do
    set -- "${1%${1##*[![:space:]]}}"
    X=${1##*[[:space:]]}
    if test -f "${X}" || test -L "${X}"; then
      EXITCODE='0'; rm -- "${X}" &&
      test -n "${VERB-}" && printf %s\\n "rm -- ${X}"
    elif test -d "${X}"; then
      emptydir "${X}" && { EXITCODE='0'; rmdir "${X}/";} &&
      test -n "${VERB-}" && printf %s\\n "rmdir ${X}/"
    fi
    set -- "${1%${X}*}"
  done
  #cat ${DBFILE} > "${TMPFILE}" &&
  #minised "s|${CPN} ${PABI}||" ${TMPFILE} > ${DBFILE}  # sed,posix
  sed -e "s|^${CPN} ${PABI}$||;/^$/d" -i ${DBFILE}  # no-posix,compat-busybox
  test "${EXITCODE:=1}" -eq '0' && printf "rmpkg \e[33m--remove\e[31m ${FN}\e[m... \e[0;34mok\e[m\n"
done

cd "${OLDPWD}/"

#rm -- "${TMPFILE:?}"  # sed,posix
