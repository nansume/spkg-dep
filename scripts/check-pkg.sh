#!/bin/sh
# File: /bin/check-pkg 0755 root:root
# Copyright (C) 2023-2026 Artjom Slepnjov, Shellgen
# License GPLv3: GNU GPL version 3 only
# http://www.gnu.org/licenses/gpl-3.0.html
# Date: 2023-08-24 15:00 UTC - last change
# Usage: ROOT_DIR=/ check-pkg app-busybox/cat x32
# Usage: check-pkg www-client/elinks[0-9]
# Sample: { check-pkg ${PKG} ${PABI} || check-pkg ${PKG} all ;} >/dev/null && continue
# $1=pkgname $2=dbfile $3=arg

IFS=" "

set -- "${*:?required: package name}" "${ROOT_DIR%/}/var/db/pkgs.db"

set -- "${1}" "${1#${1%% *}}" ${2}
set -- "${1}" "${2##* }" ${3}
set -- "${1}" "${2:-*}" ${3}

test -s "${3}" &&

while IFS= read -r ARG; do
  case ${ARG} in
    ${1}| \
    ${1%% *}\ ${2}| \
    ${1%%[[:blank:]]*}\ ${2}| \
    ${1%%[[:blank:]]*}[0-9]\ ${2}| \
    ${1%%[[:blank:]]*}[0-9][-0-9]\ ${2}| \
    ${1%%[[:blank:]]*}[0-9][-0-9][-0-9]\ ${2}| \
    ${1%%[[:blank:]]*}[0-9][-0-9][-0-9][-0-9]\ ${2}) set -- "${1}" "${2}" "${3}" "${ARG}"; break;;
  esac
done < ${3} &&

test -n "${4}" && printf '%s\n' "${4}"
