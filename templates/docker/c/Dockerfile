# C/C++ 앱 개발용 이미지. /new-app 이 {{ }} 를 채웁니다.
#   {{GCC_VERSION}}  예: 14  (공식 gcc 이미지 태그, latest 금지)
#   {{APT_PACKAGES}} 예: libssl-dev libcurl4-openssl-dev  (필요한 시스템 라이브러리, 없으면 줄 삭제)
FROM gcc:{{GCC_VERSION}}

RUN apt-get update && apt-get install -y --no-install-recommends make cmake {{APT_PACKAGES}} \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
