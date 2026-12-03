#!/bin/bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
docker pull php:8.3-apache
docker build -t "${IMAGE_REPOSITORY:-tackleza/php-apache-ext}:8.3" -f Dockerfile ../
