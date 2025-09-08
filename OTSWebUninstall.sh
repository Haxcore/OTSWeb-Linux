#!/bin/bash

#输入当前用户密码
function InputUserPWD()
{
	if [[ $ADMIN_PASSWORD == "" ]];then
		ADMIN_PASSWORD=$(zenity --password --title="请输入用户密码" --width=450 --height=150)
		result=$?
		if [[ $result -eq 1 ]]; then
			clear
			exit 1
		fi
	fi
	
	if [ -z "$ADMIN_PASSWORD" ]
	then
		echo "警告，用户密码不能为空！"
		exit 1
	fi
	root_name=$(echo "$ADMIN_PASSWORD" | sudo -S whoami 2>/dev/null)
	if [[ $root_name != "root" ]]
	then
		echo "警告，用户密码错误！"
		exit 1
	fi
}

function main()
{
	export ADMIN_USER=$(whoami)
	InputUserPWD
	echo "$ADMIN_PASSWORD" | sudo -S -E ./resource/OTSWebUninstall.sh
}
main