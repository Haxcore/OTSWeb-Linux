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

if [ -d "/opt/firebird2.5/bin" ]; then
		 
	cd /opt/firebird2.5/bin
	
	./FirebirdUninstall.sh
	
fi

# 启动停止的服务
for service in "${running_services[@]}"; do
    echo "重新启动 $service..."
    sudo systemctl start "$service"
done
