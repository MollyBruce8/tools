#!/bin/bash

echo -e "请输入\033[0;32m序号\033[0m运行命令"
echo -e "\033[0;32m 0.\033[0m系统更新 & 常用软件"
echo -e "\033[0;32m 1.\033[0m安装 vnStat"
echo -e "\033[0;32m 2.\033[0m安装 nginx"
echo -e "\033[0;32m 3.\033[0m安装 docker"
echo -e "\033[0;32m 4.\033[0m设置任务"
echo -e "\033[0;32m 5.\033[0m开启 BBR & 时区改中国"
read choice

if [ "$choice" == "0" ]; then 
  apt update -y && apt install wget curl gcc make iperf3 telnet net-tools git zip unzip -y
  apt install python3-pip -y && pip3 install pymysql && pip3 install mysql-connector
elif [ "$choice" == "1" ]; then
  apt-get remove vnstat -y
  apt-get install -y libsqlite3-dev
  wget https://humdi.net/vnstat/vnstat-2.10.tar.gz
  tar -zxvf vnstat-2.10.tar.gz
  cd vnstat-2.10
  ./configure --prefix=/usr --sysconfdir=/etc && make
  make install
  vnstatd -d
  rm /etc/systemd/system/vnstat.service
  cd /root/vnstat-2.10/examples/systemd 
  cp vnstat.service /etc/systemd/system/
  systemctl enable vnstat.service
  systemctl stop vnstat.service
  systemctl start vnstat.service
  systemctl status vnstat.service
  cd /root/
  rm -rf /root/vnstat-*
elif [ "$choice" == "2" ]; then
  apt -y install make libpcre3 libpcre3-dev openssl libssl-dev gcc zlib*
  wget http://nginx.org/download/nginx-1.23.3.tar.gz
  tar xzf nginx-1.23.3.tar.gz && cd nginx-1.23.3
  
  ./configure --prefix=/etc/nginx --sbin-path=/usr/sbin/nginx --modules-path=/usr/lib64/nginx/modules --conf-path=/etc/nginx/nginx.conf --error-log-path=/var/log/nginx/error.log --http-log-path=/var/log/nginx/access.log --pid-path=/var/run/nginx.pid --lock-path=/var/run/nginx.lock --http-client-body-temp-path=/var/cache/nginx/client_temp --http-proxy-temp-path=/var/cache/nginx/proxy_temp --http-fastcgi-temp-path=/var/cache/nginx/fastcgi_temp --http-uwsgi-temp-path=/var/cache/nginx/uwsgi_temp --http-scgi-temp-path=/var/cache/nginx/scgi_temp --user=nginx --group=nginx --with-compat --with-file-aio --with-threads --with-http_addition_module --with-http_auth_request_module --with-http_dav_module --with-http_flv_module --with-http_gunzip_module --with-http_gzip_static_module --with-http_mp4_module --with-http_random_index_module --with-http_realip_module --with-http_secure_link_module --with-http_slice_module --with-http_ssl_module --with-http_stub_status_module --with-http_sub_module --with-http_v2_module --with-mail --with-mail_ssl_module --with-stream --with-stream_realip_module --with-stream_ssl_module --with-stream_ssl_preread_module
  
  make & make install
  
  useradd nginx -s /sbin/nologin -M
  mkdir /var/cache/nginx/ && mkdir /var/cache/nginx/client_temp/
  ln -s /etc/nginx/nginx.conf /root/nginx.conf
  sed -i "s/80/63333/" /etc/nginx/nginx.conf
  nginx && netstat -ntlp

  rm -rf /usr/lib/systemd/system/nginx.service
  echo "[Unit]
  Description=A high performance web server and a reverse proxy server
  Documentation=man:nginx(8)
  After=network.target nss-lookup.target
  
  [Service]
  Type=forking
  PIDFile=/run/nginx.pid
  ExecStartPre=/usr/sbin/nginx -t -q -g 'daemon on; master_process on;'
  ExecStart=/usr/sbin/nginx -g 'daemon on; master_process on;'
  ExecReload=/usr/sbin/nginx -g 'daemon on; master_process on;' -s reload
  ExecStop=-/sbin/start-stop-daemon --quiet --stop --retry QUIT/5 --pidfile /run/nginx.pid
  TimeoutStopSec=5
  KillMode=mixed
  
  [Install]
  WantedBy=multi-user.target" >> /usr/lib/systemd/system/nginx.service
  
  systemctl enable nginx.service
  nginx -s reload
  cd /root/
  rm -rf /root/nginx-* 
elif [ "$choice" == "3" ]; then
  curl -sSL https://get.docker.com/ | sh
  systemctl start docker
  systemctl enable docker.service
elif [ "$choice" == "4" ]; then
  chmod +x /root/tools/*.py
  cp /root/tools/renwu.service /etc/systemd/system/renwu.service
  systemctl daemon-reload
  systemctl enable renwu.service
  systemctl start renwu.service
  systemctl status renwu.service
  cd /root/tools/
elif [ "$choice" == "5" ]; then 
  echo "net.core.default_qdisc=fq" >> /etc/sysctl.conf
  echo "net.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf
  sysctl -p
  lsmod | grep tcp_bbr
  cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && localectl set-locale LC_TIME=en_GB.UTF-8
  echo "export LC_ALL=C" >> /root/.bashrc && source /root/.bashrc
else
  echo "未执行任何命令"
fi