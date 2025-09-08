#!/bin/bash

current_path=$(pwd)

# 检查服务状态的函数
check_service_status_and_stop() {
    local service_name=$1  # 获取服务名称作为参数

    if systemctl is-active --quiet "$service_name"; then
        echo "$service_name 正在运行，停止..."
		running_services+=("$service_name")
		sudo systemctl stop $service_name
    fi
}

# 创建一个数组来存储在线的服务名
running_services=()

check_service_status_and_stop firebird_FFAlm.service
check_service_status_and_stop firebird_VFDatabase.service
check_service_status_and_stop firebird_SETAGDB.service
check_service_status_and_stop firebird_VFDiagnose.service
check_service_status_and_stop firebird_SOEDatabase.service
check_service_status_and_stop firebird.service

if systemctl is-active --quiet firebird2.5.service; then
    
	echo "firebird2.5服务正在运行，跳过安装"
	
else

	echo "正在安装Firebird..."
	
	# 安装 Firebird
	if [ -d "/opt/VxOTSTemp/firebird2.5" ]; then
		 
		rm -rf /opt/VxOTSTemp/firebird2.5
	   
	fi
	
	mkdir -p /opt/VxOTSTemp/firebird2.5

	tar -xvf ./FirebirdSS-OTS-2.5.7.27050-0.amd64.tar.gz -C /opt/VxOTSTemp/firebird2.5/
	#sudo apt-get install -y libncurses5
	cd /opt/VxOTSTemp/firebird2.5/
	
	sudo ./install.sh -silent 

	#拷贝配置好的security2.fdb
	sudo cp security2.fdb /opt/firebird2.5/

	# 输出提示
	echo "SYSDBA 密码已更新，并且用户 supconadmin 已添加。"

	cd /opt/firebird2.5/bin
	
	FIREBIRD_CONF="/opt/firebird2.5/firebird.conf"

	# 备份原始配置文件
	sudo cp "$FIREBIRD_CONF" "${FIREBIRD_CONF}.bak"

	# 修改端口
	sudo sed -i 's/^#RemoteServicePort = .*/RemoteServicePort = 3100/' "$FIREBIRD_CONF"

	echo "端口修改为3100"

	# 重启 Firebird 服务
	sudo systemctl restart firebird2.5

	cd $current_path
	
fi

# 启动停止的服务
for service in "${running_services[@]}"; do
    echo "重新启动 $service..."
    sudo systemctl start "$service"
done
