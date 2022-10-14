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

wget https://storage.googleapis.com/downloads.webmproject.org/releases/webp/libwebp-1.2.1.tar.gz
tar xvzf libwebp-1.2.1.tar.gz && cd libwebp-1.2.1 && ./configure --disable-dependency-tracking && make install && cd .. && rm -rf libwebp-1.2.1
apt remove gcc make -y
apt autoremove -y

# install apache
$aptInstall apache2 libapache2-mod-xsendfile

$aptInstall imagemagick \
            libapache2-mod-php8.1 \
            libssh2-1 \
            php8.1

$aptInstall php8.1-apcu \
            php8.1-bcmath \
            php8.1-cli \
            php8.1-common \
            php8.1-curl \
            php8.1-gd \
            php8.1-mysqlnd \
            php8.1-memcache \
            php8.1-memcached \
            php8.1-imagick \
            php8.1-imap \
            php8.1-intl \
            php8.1-mbstring \
            php-pear \
            php8.1-soap \
            php8.1-sqlite \
            php8.1-ssh2 \
            php8.1-xdebug \
            php8.1-xml \
            php8.1-xsl \
            php8.1-zip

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
a2enmod php8.1 rewrite headers xsendfile expires

echo "ServerTokens Prod" >> /etc/apache2/apache2.conf
echo "ServerSignature Off" >> /etc/apache2/apache2.conf

# server php settings
echo "xdebug.max_nesting_level=1000" >> /etc/php/8.1/custom.ini
echo "date.timezone=Europe/Zurich" >> /etc/php/8.1/custom.ini
ln -s /etc/php/8.1/custom.ini /etc/php/8.1/apache2/conf.d/custom.ini
ln -s /etc/php/8.1/custom.ini /etc/php/8.1/cli/conf.d/custom.ini

# install composer
curl https://getcomposer.org/composer-stable.phar > /usr/bin/composer
chmod +x /usr/bin/composer
