FROM php:8.2-apache

# Enable Apache modules required by .htaccess and reverse-proxy Location rewriting
RUN a2enmod rewrite headers

# Allow .htaccess overrides in /var/www/html and fix reverse-proxy redirects (strip internal :10000 port)
RUN sed -i '/<Directory \/var\/www\/>/,/<\/Directory>/ s/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf \
    && { \
        echo '<IfModule mod_headers.c>'; \
        echo '    Header edit Location "^https?://([^:/]+):[0-9]+(/.*)$" "https://$1$2" "expr=%{HTTP:X-Forwarded-Proto} == '\''https'\''"'; \
        echo '</IfModule>'; \
    } > /etc/apache2/conf-available/reverse-proxy.conf \
    && a2enconf reverse-proxy

# Configure recommended PHP runtime settings
RUN { \
        echo 'variables_order = "EGPCS"'; \
        echo 'date.timezone = Asia/Manila'; \
        echo 'upload_max_filesize = 16M'; \
        echo 'post_max_size = 20M'; \
        echo 'display_errors = Off'; \
        echo 'log_errors = On'; \
    } > /usr/local/etc/php/conf.d/app.ini

# Copy application source into Apache document root
COPY leave_system/leave_system/ /var/www/html/

# Ensure writable directories/files for uploads and editable content
RUN mkdir -p /var/www/html/uploads \
    && chown -R www-data:www-data /var/www/html/uploads /var/www/html/about.html \
    && chmod -R 775 /var/www/html/uploads

EXPOSE 10000

CMD ["/bin/sh", "-c", "PORT=${PORT:-10000}; sed -i \"s/Listen 80/Listen ${PORT}/g\" /etc/apache2/ports.conf && sed -i \"s/:80/:${PORT}/g\" /etc/apache2/sites-available/000-default.conf && exec apache2-foreground"]
