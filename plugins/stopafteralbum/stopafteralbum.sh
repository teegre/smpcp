# shellcheck shell=bash

#
# .▄▄ · • ▌ ▄ ·.  ▄▄▄· ▄▄·  ▄▄▄· super
# ▐█ ▀. ·██ ▐███▪▐█ ▄█▐█ ▌▪▐█ ▄█ music
# ▄▀▀▀█▄▐█ ▌▐▌▐█· ██▀·██ ▄▄ ██▀· player
# ▐█▄▪▐███ ██▌▐█▌▐█▪·•▐███▌▐█▪·• client
#  ▀▀▀▀ ▀▀  █▪▀▀▀.▀   ·▀▀▀ .▀    plus+
#
# This file is a smpcp plugin.
# Copyright (C) 2021-2026, Stéphane MEYER.
#
# Smpcp is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
# See the GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program. If not, see <https://www.gnu.org/licenses/>
#
# STOP AFTER ALBUM PLUGIN
# C : 2026/12/03
# M : 2026/12/03
# D : In normal/album mode stop playback when album is over.

# version
export PLUG_STOPAFTERALBUM_VERSION="0.1"

help_stopafteralbum() {
    echo "args=on|off; desc=stop playback when current album is over."
}

plug_stopafteralbum() {

    state || return

    local temp_album_mode actual_mode
    temp_album_mode="$(read_config temporary_album_mode)"
    actual_mode="$(read_config mode)"

    [[ $temp_album_mode == "off" && $actual_mode != "album" ]] && {
        message M "nothing to do."
        return
    }

    local cur nx
    cur="$(get_current "%album%")" || return
    nx="$(get_next "%album%")" || return

    [[ $nx ]] || write_config stop_after_album off;

    [[ $nx != $cur ]] && {
        oneshot &> /dev/null || oneshot on
        write_config stop_after_album off
        return
    }

    local pgstatus
    pgstatus="$(read_config stop_after_album)" || "off"

    case $1 in
        on ) write_config stop_after_album on ;;
        off) write_config stop_after_album off ;;
        "" ) message M "stop after album: $pgstatus"; [[ $1 == "on" ]] && return 0; return 1 ;;
        *  ) message E "invalid argument."; return 1;
    esac

    message M "stop after album: ${1}."
}

__plug_stopafteralbum_notify() {
    local pgstatus
    pgstatus="$(read_config stop_after_album)" || return

    [[ $pgstatus == "off" ]] && return

    if [[ $1 == "play" || $1 == "change" || $1 == "added" ]]; then {
        local cur nx

        cur="$(get_current "%album%")"
        nx="$(get_next "%album%")"

        [[ $nx ]] ||  { 
            write_config stop_after_album off;
            return
        }

        [[ $nx != $cur ]] && {
            oneshot -n on
            write_config stop_after_album off
        }
    }
    fi
}
