#!/bin/bash

set -e

export LC_ALL=C
export DEBIAN_FRONTEND=noninteractive
aptInstall='apt-get install -y --no-install-recommends'

# sury for 8.3
curl -sSLo /usr/share/keyrings/deb.sury.org-php.gpg https://packages.sury.org/php/apt.gpg
sh -c 'echo "deb [signed-by=/usr/share/keyrings/deb.sury.org-php.gpg] https://packages.sury.org/php/ $(lsb_release -sc) main" > /etc/apt/sources.list.d/php.list'

apt-get update

$aptInstall gcc \
            make \
            libjpeg-dev \
            libpng-dev \
            libtiff-dev \
            libgif-dev \
            webp \
            locales \
            apache2 \
            libapache2-mod-xsendfile \
            imagemagick \
            libapache2-mod-php8.3 \
            libssh2-1 \
            php8.3 \
            php8.3-apcu \
            php8.3-bcmath \
            php8.3-cli \
            php8.3-common \
            php8.3-curl \
            php8.3-gd \
            php8.3-mysqlnd \
            php8.3-memcache \
            php8.3-memcached \
            php8.3-imagick \
            php8.3-imap \
            php8.3-intl \
            php8.3-mbstring \
            php-pear \
            php8.3-soap \
            php8.3-sqlite \
            php8.3-ssh2 \
            php8.3-xdebug \
            php8.3-xml \
            php8.3-xsl \
            php8.3-zip

# webp support for imagemagick: https://github.com/rosell-dk/webp-convert/wiki/Installing-Imagick-extension-with-WebP-support
wget https://storage.googleapis.com/downloads.webmproject.org/releases/webp/libwebp-1.3.2.tar.gz
tar xvzf libwebp-1.3.2.tar.gz && cd libwebp-1.3.2 && ./configure --disable-dependency-tracking && make install && cd .. && rm -rf libwebp-1.3.2
apt remove gcc make -y


# Set locale to de_CH.UTF-8
sed -i '/de_CH.UTF-8/s/^# //g' /etc/locale.gen && locale-gen

apt autoremove -y
apt-get clean

# install runit apache service
/docker_build/services/apache2/apache2.sh

# enable php modules
phpenmod bcmath \
         curl \
         gd \
         memcache \
         memcached \
         mysqlnd \
         imagick \
         imap \
         intl \
         xdebug

# enable apache modules
a2enmod php8.3 rewrite headers xsendfile expires

echo "ServerTokens Prod" >> /etc/apache2/apache2.conf
echo "ServerSignature Off" >> /etc/apache2/apache2.conf

# server php settings
echo "xdebug.max_nesting_level=1000" >> /etc/php/8.3/custom.ini
echo "date.timezone=Europe/Zurich" >> /etc/php/8.3/custom.ini
ln -s /etc/php/8.3/custom.ini /etc/php/8.3/apache2/conf.d/custom.ini
ln -s /etc/php/8.3/custom.ini /etc/php/8.3/cli/conf.d/custom.ini

# install composer
curl https://getcomposer.org/composer-stable.phar > /usr/bin/composer
chmod +x /usr/bin/composer
