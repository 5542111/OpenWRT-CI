#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY

FEEDS_FILE="./feeds.conf.default"

#添加软件源：ADD_FEED <名称> <仓库地址>
ADD_FEED() {
	local NAME=$1
	local URL=$2

	[ -f "$FEEDS_FILE" ] || return 0

	if grep -qE "^src-git[[:space:]]+$NAME([[:space:]]|$)" "$FEEDS_FILE"; then
		echo "Feed $NAME is already configured!"
		return 0
	fi

	echo "src-git $NAME $URL" >> "$FEEDS_FILE"
	echo "Feed $NAME has been configured!"
}

#Honk透明代理与管理界面
case "${WRT_CONFIG:-}" in
	*[Hh][Oo][Nn][Kk]*)
		ADD_FEED "honk" "https://github.com/kenzok8/openwrt-honk.git"
		;;
esac
