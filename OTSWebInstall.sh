#!/bin/bash

#输入当前用户密码
function InputUserPWD()
{
	if [[ $ADMIN_PASSWORD == "" ]]; then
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

#判断是否使用root用户或sudo调用此脚本
function CheckNotRoot()
{
	if [[ $(id -u) == 0 ]]; then
		echo "警告，请在管理员用户下运行，请勿使用sudo或者root用户调用此脚本"
		exit 1
	fi
}

function main()
{
	CheckNotRoot
	export ADMIN_USER=$(whoami)
	InputUserPWD
	export ADMIN_PWD=$ADMIN_PASSWORD
	echo "$ADMIN_PASSWORD" | sudo -S -E ./resource/OTSWebInstall.sh
}
main