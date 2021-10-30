#!/bin/bash

set -e

export LC_ALL=C
export DEBIAN_FRONTEND=noninteractive
aptInstall='apt-get install -y --no-install-recommends'

# add repo for stretch
wget -O /etc/apt/trusted.gpg.d/php.gpg https://packages.sury.org/php/apt.gpg
sh -c 'echo "deb https://packages.sury.org/php/ $(lsb_release -sc) main" > /etc/apt/sources.list.d/php.list'

apt-get update

# webp support for imagemagick: https://github.com/rosell-dk/webp-convert/wiki/Installing-Imagick-extension-with-WebP-support
$aptInstall gcc \
            make \
            libjpeg-dev \
            libpng-dev \
            libtiff-dev \
            libgif-dev \
            webp

wget https://storage.googleapis.com/downloads.webmproject.org/releases/webp/libwebp-1.1.0.tar.gz
tar xvzf libwebp-1.1.0.tar.gz && cd libwebp-1.1.0 && ./configure --disable-dependency-tracking && make install && cd .. && rm -rf libwebp-1.1.0
apt remove gcc make -y
apt autoremove -y

# install apache
$aptInstall apache2 libapache2-mod-xsendfile

$aptInstall imagemagick \
            libapache2-mod-php8.0 \
            libssh2-1 \
            php8.0

$aptInstall php8.0-apcu \
            php8.0-apcu-bc \
            php8.0-bcmath \
            php8.0-cli \
            php8.0-common \
            php8.0-curl \
            php8.0-gd \
            php8.0-mysqlnd \
            php8.0-memcache \
            php8.0-memcached \
            php8.0-imagick \
            php8.0-imap \
            php8.0-intl \
            php8.0-mbstring \
            php-pear \
            php8.0-soap \
            php8.0-sqlite \
            php8.0-ssh2 \
            php8.0-xdebug \
            php8.0-xml \
            php8.0-xsl \
            php8.0-zip

apt-get clean
rm -rf /var/lib/apt/lists/*
rm -rf /tmp/*

# install runit apache service
/.build/services/apache2/apache2.sh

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
a2enmod php8.0 rewrite headers xsendfile expires

echo "ServerTokens Prod" >> /etc/apache2/apache2.conf
echo "ServerSignature Off" >> /etc/apache2/apache2.conf

# server php settings
echo "xdebug.max_nesting_level=1000" >> /etc/php/8.0/custom.ini
echo "date.timezone=Europe/Zurich" >> /etc/php/8.0/custom.ini
ln -s /etc/php/8.0/custom.ini /etc/php/8.0/apache2/conf.d/custom.ini
ln -s /etc/php/8.0/custom.ini /etc/php/8.0/cli/conf.d/custom.ini

# install composer
curl https://getcomposer.org/composer-stable.phar > /usr/bin/composer
chmod +x /usr/bin/composer
