# Verificar que los servicios están corriendo
sudo systemctl status apache2
sudo systemctl status nginx

# Verificar que están escuchando en los puertos correctos
sudo netstat -tulpn | grep -E '8000|8080'
# o usando ss
sudo ss -tulpn | grep -E '8000|8080'

# Probar con curl
curl http://localhost:8000
curl http://localhost:8080