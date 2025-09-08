#!/bin/bash
# 确保目标路径存在
if [ ! -d "/opt/OTSWeb/Data/OTSData" ]; then
    echo "目录 /opt/OTSWeb/Data/OTSData 不存在，正在创建..."
    mkdir -p /opt/OTSWeb/Data/OTSData
fi
if [ ! -d "/opt/OTSWeb/Data/OTSInstall" ]; then
    echo "目录 /opt/OTSWeb/Data/OTSInstall 不存在，正在创建..."
    mkdir -p /opt/OTSWeb/Data/OTSInstall
fi
if [ ! -d "/opt/OTSWeb/Data/OTSObject" ]; then
    echo "目录 /opt/OTSWeb/Data/OTSObject 不存在，正在创建..."
    mkdir -p /opt/OTSWeb/Data/OTSObject
fi
#复制minio
echo "正在复制安装文件..."
cp ./resource/minio /opt/OTSWeb
cp ./resource/LibreOffice_24.2.5_Linux_x86-64_rpm.tar.gz /opt/OTSWeb
cp ./resource/elasticsearch-8.11.3-linux-x86_64.tar.gz /opt/OTSWeb
cp ./resource/redis-5.0.10.tar.gz /opt/OTSWeb
cp ./resource/otp_src_23.3.1.tar.gz /opt/OTSWeb
cp ./resource/ncurses-6.3.tar.gz /opt/OTSWeb
cp ./resource/apache-tomcat-9.0.91.tar.gz /opt/OTSWeb
cp ./resource/FirebirdSS-OTS-2.5.7.27050-0.amd64.tar.gz /opt/OTSWeb
cp ./resource/firebird_install.sh /opt/OTSWeb
cp ./resource/firebird_uninstall.sh /opt/OTSWeb
cp ./resource/rabbitmq-server-3.9.13-1.el7.noarch.rpm /opt/OTSWeb
cp ./resource/jdk-8u181-linux-x64.tar.gz /opt/OTSWeb
cp ./OTSWebUninstall.sh /opt/OTSWeb
cp -n ./resource/web.fdb /opt/OTSWeb
cp ./resource/mainFrame.war /opt/OTSWeb
cp ./resource/OTSLocalServer-Setup.tar.gz /opt/OTSWeb/Data/OTSData
cp -r ./resource/DOGServer /opt/OTSWeb
echo "复制完成开始安装"
cd /opt/OTSWeb

sudo chmod +x minio
sudo cp minio /usr/local/bin/
chmod 777 /opt/OTSWeb/OTSWebUninstall.sh

if [ ! -d "/opt/OTSWeb/jdk1.8.0_181" ]; then
    echo "正在解压 JDK..."
    tar -xvf jdk-8u181-linux-x64.tar.gz -C /opt/OTSWeb
fi
chmod +x /opt/OTSWeb/jdk1.8.0_181/bin/java
chmod +x /opt/OTSWeb/jdk1.8.0_181/bin/javac
chmod +x /opt/OTSWeb/jdk1.8.0_181/jre/bin/java

# 设置 Java 环境变量
echo "export JAVA_opt=/opt/OTSWeb/jdk1.8.0_181" >> ~/.bashrc
echo "export CLASSPATH=\$JAVA_opt/lib" >> ~/.bashrc
echo "export PATH=\$PATH:\$JAVA_opt/bin" >> ~/.bashrc
source ~/.bashrc

# 解压和设置 Tomcat
tar -xvf apache-tomcat-9.0.91.tar.gz -C /opt/OTSWeb
chmod +x /opt/OTSWeb/apache-tomcat-9.0.91/bin/catalina.sh
chmod +x /opt/OTSWeb/apache-tomcat-9.0.91/bin/startup.sh
chmod +x /opt/OTSWeb/apache-tomcat-9.0.91/bin/shutdown.sh

cp mainFrame.war /opt/OTSWeb/apache-tomcat-9.0.91/webapps

# 设置 Tomcat 环境变量
echo "export CATALINA_opt=/opt/OTSWeb/apache-tomcat-9.0.91" >> ~/.bashrc
echo "export PATH=\$PATH:\$CATALINA_opt/bin" >> ~/.bashrc
echo "export CATALINA_HOME=/opt/OTSWeb/apache-tomcat-9.0.91" >> ~/.bashrc
echo "export PATH=$PATH:$CATALINA_HOME/bin" >> ~/.bashrc
source ~/.bashrc

chmod +x /opt/OTSWeb/firebird_install.sh
chmod +x /opt/OTSWeb/firebird_uninstall.sh
sudo /opt/OTSWeb/firebird_install.sh

# 检查文件是否存在
if [[ -e /opt/OTSWeb/Data/web.fdb ]]; then
	echo "web.fdb已存在"
else
	echo "复制web.fdb"
	cd /opt/OTSWeb
    cp web.fdb /opt/OTSWeb/Data
	chmod 777 /opt/OTSWeb/Data/web.fdb
    echo "文件已复制"
fi

cd /opt/OTSWeb
tar -xvf ncurses-6.3.tar.gz > /dev/null
cd ./ncurses-6.3
./configure
make
make install


# 安装和设置 RabbitMQ
cd /opt/OTSWeb
tar -xvf otp_src_23.3.1.tar.gz > /dev/null
cd /opt/OTSWeb/otp_src_23.3.1
sudo ./configure
make 
make install

if pgrep -f rabbitmq-server > /dev/null; then
    echo "rabbitmq-server 服务已存在，跳过安装。"
else
	cd /opt/OTSWeb
	sudo rpm -ivh rabbitmq-server-3.9.13-1.el7.noarch.rpm --nodeps
	systemctl start rabbitmq-server
	systemctl enable rabbitmq-server
	sudo rabbitmq-plugins enable rabbitmq_management
fi

# 安装 Redis
	cd /opt/OTSWeb
	tar -xvf redis-5.0.10.tar.gz -C /opt/OTSWeb > /dev/null
#sudo yum install build-essential tcl
if pgrep -f redis > /dev/null; then
    echo "redis 服务已存在，跳过安装。"
else
	cd /opt/OTSWeb/redis-5.0.10
	sudo make MALLOC=libc
	sudo make install MALLOC=libc
	sudo make test
	# 编辑 redis.conf
	sudo sed -i 's/daemonize no/daemonize yes/' /opt/OTSWeb/redis-5.0.10/redis.conf
	#sudo adduser --system --group --no-create-opt redis
	#sudo chown redis:redis /opt/OTSWeb/redis-5.0.10/redis.conf

	# 创建 redis.service
cat <<EOL | sudo tee /etc/systemd/system/redis.service
[Unit]
Description=redis-server
After=network.target

[Service]
Type=forking
ExecStart=/usr/local/bin/redis-server /opt/OTSWeb/redis-5.0.10/redis.conf
ExecStop=/usr/local/bin/redis-cli shutdown
PrivateTmp=true
Restart=always

[Install]
WantedBy=multi-user.target
EOL

# 启动 redis
sudo systemctl daemon-reload
sudo systemctl start redis
sudo systemctl enable redis
fi


# 安装 LibreOffice
cd /opt/OTSWeb
tar -xvf LibreOffice_24.2.5_Linux_x86-64_rpm.tar.gz
cd /opt/OTSWeb/LibreOffice_24.2.5.2_Linux_x86-64_rpm/RPMS
sudo rpm -ivh *.rpm
# 修改 LibreOffice 文件名
sudo mv /opt/libreoffice24.2 /opt/libreoffice
sudo ln -s /opt/libreoffice/program/soffice /usr/local/bin/libreoffice
# 添加环境变量
echo "export PATH=\$PATH:/opt/libreoffice/program" >> ~/.bashrc
source ~/.bashrc

# 创建 LibreOffice service
cat <<EOL | sudo tee /etc/systemd/system/libreoffice.service
[Unit]
Description=LibreOffice Service
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/libreoffice --headless --accept="socket,host=127.0.0.1,port=8100;urp;" --nologo --nodefault --nofirststartwizard
Restart=always

[Install]
WantedBy=multi-user.target
EOL

# 启动 LibreOffice
sudo systemctl daemon-reload
sudo systemctl start libreoffice.service
sudo systemctl enable libreoffice.service


# 创建 MinIO service
cat <<EOL | sudo tee /etc/systemd/system/minio.service
[Unit]
Description=MinIO
Documentation=https://docs.min.io
Wants=network-online.target
After=network-online.target

[Service]
ExecStart=/usr/local/bin/minio server /opt/OTSWeb/Data
Restart=always
EnvironmentFile=-/etc/default/minio

[Install]
WantedBy=multi-user.target
EOL

sudo systemctl daemon-reload
sudo systemctl start minio
sudo systemctl enable minio

# 安装和设置 Elasticsearch
cd /opt/OTSWeb
tar -xvf elasticsearch-8.11.3-linux-x86_64.tar.gz
echo "export PATH=\$PATH:/opt/OTSWeb/elasticsearch-8.11.3/bin" >> ~/.bashrc
source ~/.bashrc
sudo chmod 777 /opt/OTSWeb/elasticsearch-8.11.3

# 创建 Elasticsearch service
cat <<EOL | sudo tee /etc/systemd/system/elasticsearch.service
[Unit]
Description=Elasticsearch
Documentation=http://www.elastic.co
Wants=network-online.target
After=network-online.target

[Service]
Type=forking
User=ots
Group=ots
ExecStart=/opt/OTSWeb/elasticsearch-8.11.3/bin/elasticsearch -d
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOL

sudo systemctl daemon-reload
sudo systemctl start elasticsearch.service
sudo systemctl enable elasticsearch.service

cat <<EOL | sudo tee /etc/systemd/system/tomcat.service
[Unit]
Description=Apache Tomcat Web Application Container
After=network.target

[Service]
Type=forking
Environment=CATALINA_HOME=/opt/OTSWeb/apache-tomcat-9.0.91
Environment=JAVA_HOME=/opt/OTSWeb/jdk1.8.0_181
ExecStart=/opt/OTSWeb/apache-tomcat-9.0.91/bin/catalina.sh start
ExecStop=/opt/OTSWeb/apache-tomcat-9.0.91/bin/catalina.sh stop

[Install]
WantedBy=multi-user.target
EOL

sudo systemctl daemon-reload
sudo systemctl start tomcat
sudo systemctl enable tomcat

# 狗授权检测服务
sudo chmod +x /opt/OTSWeb/DOGServer/OTSWebDogCheckServer
cat <<EOL | sudo tee /etc/systemd/system/OTSWebDogCheckServer.service
[Unit]
Description=OTSWebDogCheckServer
After=network.target

[Service]
Type=simple
ExecStart=/bin/bash /opt/OTSWeb/DOGServer/DogCheckServer.sh
WorkingDirectory=/opt/VxOTS/bin
Restart=on-failure
User=root
Group=root

[Install]
WantedBy=multi-user.target

EOL

sudo systemctl daemon-reload
sudo systemctl start OTSWebDogCheckServer
sudo systemctl enable OTSWebDogCheckServer

# 更新防火墙规则
if ! systemctl is-active --quiet firewalld; then
	echo "防火墙已关闭。"
else
	sudo firewall-cmd --zone=public --add-port=8080/tcp --permanent
	sudo firewall-cmd --reload
fi

# 修改 Tomcat 端口
#sudo sed -i 's/port="8080"/port="8801"/' /opt/OTSWeb/apache-tomcat-9.0.91/conf/server.xml

# 修改inotify监听限制
if ! grep -q '^fs.inotify.max_user_watches=' /etc/sysctl.conf; then
  echo 'fs.inotify.max_user_watches=524288' | sudo tee -a /etc/sysctl.conf
  sudo sysctl -p
else
  echo "fs.inotify.max_user_watches already set in /etc/sysctl.conf"
fi

sleep 20

sudo systemctl restart libreoffice.service
sudo systemctl restart tomcat

echo "所有命令已成功执行！"
