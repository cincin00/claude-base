# PHP 앱 개발용 이미지. /new-app 이 {{ }} 를 채웁니다.
#   {{PHP_VERSION}}  예: 8.3  (공식 이미지 태그, latest 금지)
#   {{EXTENSIONS}}   예: pdo_mysql gd intl zip  (공백으로 구분)
FROM php:{{PHP_VERSION}}-cli

# 확장 모듈과 거기에 필요한 시스템 라이브러리를 한 번에 설치
COPY --from=ghcr.io/mlocati/php-extension-installer /usr/bin/install-php-extensions /usr/local/bin/
RUN install-php-extensions {{EXTENSIONS}}

# Composer (PHP 패키지 관리자)
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
RUN apt-get update && apt-get install -y --no-install-recommends git unzip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
