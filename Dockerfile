FROM php:7.2-apache
RUN docker-php-ext-install mysqli
RUN printf 'DirectoryIndex disabled\nDirectoryIndex index.html index.php\nRedirectMatch 302 "^/$" "/index.html"\n' > /etc/apache2/conf-enabled/zz-home.conf
COPY src/ /var/www/html/
