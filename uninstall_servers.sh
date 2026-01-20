#!/bin/bash

# Script para desinstalar Apache y Nginx

# Verificar si el script se ejecuta como root
if [ "$EUID" -ne 0 ]; then 
    echo "Por favor, ejecuta este script como root o con sudo"
    exit 1
fi

echo "Deteniendo servicios..."
systemctl stop apache2
systemctl stop nginx

echo "Deshabilitando servicios..."
systemctl disable apache2
systemctl disable nginx

echo "Eliminando configuraciones..."

rm -f /etc/apache2/sites-enabled/apache-8000.conf
rm -f /etc/apache2/sites-available/apache-8000.conf

echo "Listen 80" > /etc/apache2/ports.conf

rm -f /etc/nginx/sites-enabled/nginx-8080
rm -f /etc/nginx/sites-available/nginx-8080

# Crear configuración por defecto de Nginx
cat > /etc/nginx/sites-available/default << 'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    
    root /var/www/html;
    index index.html index.htm;
    
    server_name _;
    
    location / {
        try_files $uri $uri/ =404;
    }
}
EOF

ln -sf /etc/nginx/sites-available/default /etc/nginx/sites-enabled/

echo "Eliminando directorios creados..."
rm -rf /var/www/html-apache
rm -rf /var/www/html-nginx

echo "Desinstalando Apache y Nginx..."
apt-get purge -y apache2* nginx* --auto-remove
apt-get autoremove -y

echo "Limpiando archivos residuales..."
rm -rf /etc/apache2
rm -rf /etc/nginx
rm -rf /var/lib/apache2
rm -rf /var/lib/nginx
rm -rf /var/log/apache2
rm -rf /var/log/nginx

apt-get autoremove -y
apt-get autoclean

echo ""
echo "========================================"
echo "Desinstalación completada exitosamente!"
echo "========================================"