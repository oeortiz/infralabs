#!/bin/bash

# Apache: puerto 8000
# Nginx: puerto 8080


if [ "$EUID" -ne 0 ]; then 
    echo "Por favor, ejecuta este script como root o con sudo"
    exit 1
fi


echo "Actualizando repositorios..."
apt-get update

echo "Instalando Apache..."
apt-get install -y apache2

echo "Configurando Apache en puerto 8000..."


cat > /etc/apache2/sites-available/apache-8000.conf << 'EOF'
<VirtualHost *:8000>
    ServerAdmin webmaster@localhost
    DocumentRoot /var/www/html-apache
    
    ErrorLog ${APACHE_LOG_DIR}/error-8000.log
    CustomLog ${APACHE_LOG_DIR}/access-8000.log combined
</VirtualHost>
EOF

mkdir -p /var/www/html-apache

cat > /var/www/html-apache/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Apache en Puerto 8000</title>
</head>
<body>
    <h1>Apache funcionando en el puerto 8000</h1>
    <p>Servidor Apache instalado y configurado correctamente.</p>
</body>
</html>
EOF

echo "Listen 8000" > /etc/apache2/ports.conf

a2ensite apache-8000.conf

echo "Instalando Nginx..."
apt-get install -y nginx

echo "Configurando Nginx en puerto 8080..."

cat > /etc/nginx/sites-available/nginx-8080 << 'EOF'
server {
    listen 8080;
    listen [::]:8080;
    
    root /var/www/html-nginx;
    index index.html index.htm;
    
    server_name _;
    
    location / {
        try_files $uri $uri/ =404;
    }
}
EOF

mkdir -p /var/www/html-nginx

cat > /var/www/html-nginx/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Nginx en Puerto 8080</title>
</head>
<body>
    <h1>Nginx funcionando en el puerto 8080</h1>
    <p>Servidor Nginx instalado y configurado correctamente.</p>
</body>
</html>
EOF

# Habilitar sitio de Nginx
ln -sf /etc/nginx/sites-available/nginx-8080 /etc/nginx/sites-enabled/

# Deshabilitar configuración por defecto de Nginx
rm -f /etc/nginx/sites-enabled/default

echo "Reiniciando servicios..."

systemctl restart apache2

systemctl restart nginx

systemctl enable apache2
systemctl enable nginx

echo "Verificando estado de los servicios..."
echo ""
echo "Estado de Apache:"
systemctl status apache2 --no-pager | grep -E "Active:|Loaded:"
echo ""
echo "Estado de Nginx:"
systemctl status nginx --no-pager | grep -E "Active:|Loaded:"

echo ""
echo "Verificando puertos en uso:"
echo "Puerto 8000 (Apache):"
ss -tulpn | grep :8000 || echo "Apache no está escuchando en el puerto 8000"
echo ""
echo "Puerto 8080 (Nginx):"
ss -tulpn | grep :8080 || echo "Nginx no está escuchando en el puerto 8080"

echo ""
echo "========================================"
echo "Instalación completada exitosamente!"
echo "========================================"