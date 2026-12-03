#!/bin/bash
set -euo pipefail

if [[ ${1:-} != "" && ${1:-} != "--build-only" ]]; then
    echo "Usage: $0 [--build-only]" >&2
    exit 2
fi
if [[ -n ${IMAGE_REPOSITORY:-} && ${1:-} != "--build-only" ]]; then
    echo "IMAGE_REPOSITORY requires --build-only" >&2
    exit 2
fi
cd "$(dirname "${BASH_SOURCE[0]}")"

versions=(8.2 8.3 8.4 8.5 latest)

for version in "${versions[@]}"; do
    (cd "$version" && bash -e build.sh)
done

for version in "${versions[@]}"; do
    image="${IMAGE_REPOSITORY:-tackleza/php-apache-ext}:$version"
    for extension in mongodb redis imagick imap; do
        docker run --rm --entrypoint php "$image" --ri "$extension"
    done
    docker run --rm --entrypoint php "$image" -r '
        foreach (["mongodb" => "2.5.9", "redis" => "6.3.0", "imagick" => "3.8.1"] as $name => $version) {
            if (phpversion($name) !== $version) { exit(1); }
        }
        $document = ["_id" => new MongoDB\BSON\ObjectId("000000000000000000000001"), "message" => "driver smoke"];
        $decoded = MongoDB\BSON\Document::fromPHP($document)->toPHP(["root" => "array"]);
        if ((string) $decoded["_id"] !== (string) $document["_id"] || $decoded["message"] !== $document["message"]) { exit(1); }
        new MongoDB\Driver\Manager("mongodb://127.0.0.1:1", ["serverSelectionTimeoutMS" => 10]);
        echo "MongoDB BSON round-trip and driver initialization passed", PHP_EOL;
    '
    docker run --rm --entrypoint apache2ctl "$image" -t
done

if [[ ${1:-} != "--build-only" ]]; then
    for version in "${versions[@]}"; do
        (cd "$version" && bash -e push.sh)
    done
fi
