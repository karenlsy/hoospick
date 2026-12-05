
FROM php:8.4-apache

# install the PHP MySQL extension for PDO
RUN docker-php-ext-install pdo_mysql

# copy the HooEats files into the web server directory
COPY . /var/www/html/

# configure Apache to listen on Cloud Run's port
ENV PORT=8080

RUN sed -i 's/80/${PORT}/g' \
    /etc/apache2/ports.conf \
    /etc/apache2/sites-available/000-default.conf

EXPOSE 8080

CMD ["apache2-foreground"]
