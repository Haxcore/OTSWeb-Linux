#!/bin/bash

# 停止Tomcat服务
if systemctl is-active --quiet tomcat.service; then
	sudo systemctl stop tomcat.service
fi

# 卸载Java
sudo sed -i '/^export JAVA_opt=\/opt\/OTSWeb\/jdk1.8.0_181/d' ~/.bashrc
sudo sed -i '/^export CLASSPATH=\$JAVA_opt\/lib/d' ~/.bashrc
sudo sed -i '/^export PATH=\$PATH:\$JAVA_opt\/bin/d' ~/.bashrc
source ~/.bashrc

# 卸载Tomcat
sudo systemctl disable tomcat.service
sudo systemctl daemon-reload
sudo rm /etc/systemd/system/tomcat.service
sudo sed -i '/^export CATALINA_opt=\/opt\/OTSWeb\/apache-tomcat-9.0.91/d' ~/.bashrc
sudo sed -i '/^export PATH=\$PATH:\$CATALINA_opt\/bin/d' ~/.bashrc
sudo sed -i '/^export CATALINA_HOME=\/opt\/OTSWeb\/apache-tomcat-9.0.91/d' ~/.bashrc
sudo sed -i '/^export PATH=\$PATH:\$CATALINA_HOME\/bin/d' ~/.bashrc
source ~/.bashrc

# 卸载Firebird
#sudo systemctl stop firebird
#sudo systemctl disable firebird
#sudo rm /etc/rc.d/init.d/firebird
#sudo rm -rf /opt/firebird
#sudo systemctl daemon-reload

# 卸载RabbitMQ
sudo systemctl stop rabbitmq-server
sudo systemctl disable rabbitmq-server
sudo systemctl daemon-reload
sudo rm /usr/lib/systemd/system/rabbitmq-server.service
sudo rm /etc/systemd/system/rabbitmq-server.service
# 删除配置和数据
sudo rpm -e rabbitmq-server-3.9.13-1.el7.noarch
sudo rm -rf /etc/rabbitmq/
sudo rm -rf /var/lib/rabbitmq/
sudo rm -rf /var/log/rabbitmq/

# 卸载Redis
sudo systemctl stop redis
sudo systemctl disable redis
sudo systemctl daemon-reload
sudo rm /etc/systemd/system/redis.service
cd /opt/OTSWeb/redis-5.0.10
sudo make uninstall
sudo rm -rf /opt/OTSWeb/redis-5.0.10

# 卸载Minio
sudo systemctl stop minio
sudo systemctl disable minio
sudo systemctl daemon-reload
sudo rm /etc/systemd/system/minio.service
sudo rm /usr/local/bin/minio

# 卸载LibreOffice
#sudo systemctl stop libreoffice.service
#sudo systemctl disable libreoffice.service
#sudo systemctl daemon-reload
#sudo rm /etc/systemd/system/libreoffice.service
#sudo sed -i '/^export PATH=\$PATH:\/opt\/libreoffice\/program/d' ~/.bashrc
#source ~/.bashrc
#sudo rm /usr/local/bin/libreoffice
#sudo rpm -e $(rpm -qa | grep -i libreoffice)
#sudo rm -rf /opt/libreoffice

# 卸载ElasticSearch
sudo systemctl stop elasticsearch.service
sudo systemctl disable elasticsearch.service
sudo systemctl daemon-reload
sudo rm /etc/systemd/system/elasticsearch.service
sudo sed -i '/^export PATH=\$PATH:\/opt\/OTSWeb\/elasticsearch-8.11.3\/bin/d' ~/.bashrc
source ~/.bashrc

# 数据备份
sudo mkdir /tmp/OTSWeb_backup
sudo tar -czvf /opt/OTSWeb_Data_backup_$(%Y%m%d).tar.gz -C /opt/OTSWeb Data
sudo cp /opt/OTSWeb_Data_backup_*.tar.gz /tmp/OTSWeb_backup
sudo rm -rf /opt/OTSWeb/apache-tomcat-9.0.91
sudo rm -rf /opt/OTSWeb/elasticsearch-8.11.3
sudo rm -rf /opt/OTSWeb/FirebirdSS-2.5.7.27050-0.amd64
sudo rm -rf /opt/OTSWeb/LibreOffice_24.2.5.2_Linux_x86-64_rpm
sudo rm -rf /opt/OTSWeb/otp_src_23.3.1
sudo rm -rf /opt/OTSWeb/ncurses-6.3
sudo rm -rf /opt/OTSWeb/jdk1.8.0_181
sudo rm -rf /opt/OTSWeb/DOGServer
sudo rm /opt/OTSWeb/apache-tomcat-9.0.91.tar.gz
sudo rm /opt/OTSWeb/elasticsearch-8.11.3-linux-x86_64.tar.gz
sudo rm /opt/OTSWeb/FirebirdSS-OTS-2.5.7.27050-0.amd64.tar.gz
sudo rm /opt/OTSWeb/firebird_install.sh
sudo rm /opt/OTSWeb/firebird_uninstall.sh
sudo rm /opt/OTSWeb/jdk-8u181-linux-x64.tar.gz
sudo rm /opt/OTSWeb/LibreOffice_24.2.5_Linux_x86-64_rpm.tar.gz
sudo rm /opt/OTSWeb/mainFrame.war
sudo rm /opt/OTSWeb/minio
sudo rm /opt/OTSWeb/ncurses-6.3.tar.gz
sudo rm /opt/OTSWeb/otp_src_23.3.1.tar.gz
sudo rm /opt/OTSWeb/rabbitmq-server-3.9.13-1.el7.noarch.rpm
sudo rm /opt/OTSWeb/redis-5.0.10.tar.gz
sudo rm /opt/OTSWeb/OTSWebUninstall.sh
