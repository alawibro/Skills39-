#!/bin/bash
# Jalankan di web01 dan web02:  bash backend.sh web01   |   bash backend.sh web02
set -e
N=$1
case $N in web01|web02) ;; *) echo "Pakai: $0 web01|web02"; exit 1;; esac
apt update && apt install -y apache2 curl
grep -qx 'Listen 8080' /etc/apache2/ports.conf || echo 'Listen 8080' >> /etc/apache2/ports.conf
mkdir -p /var/www/backend
echo "<h1>Hello from $N</h1>" > /var/www/backend/index.html
cat > /etc/apache2/sites-available/backend.conf <<EOT
<VirtualHost *:8080>
    DocumentRoot /var/www/backend
</VirtualHost>
EOT
a2ensite backend
a2dissite 000-default || true
apache2ctl configtest
systemctl enable apache2
systemctl restart apache2
curl -s http://127.0.0.1:8080
