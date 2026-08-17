#!/bin/bash

build_image() {
    local DOCKERFILE=$1
    shift
    local EXTRA_TAGS=("$@")
    local REPO="puggan/php-ext"
    local BUILD_ID="verify-$(echo "$DOCKERFILE" | md5sum | cut -c1-8)-$$"

    echo "--- [${BUILD_ID}] Building $DOCKERFILE ---"
    docker buildx build --load -f "$DOCKERFILE" -t "$BUILD_ID" .

    local FULL_PHP=$(docker run --rm "$BUILD_ID" php -r 'echo PHP_VERSION;')
    local COMP_VER=$(docker run --rm "$BUILD_ID" env | grep '^COMPOSER_VERSION=' | cut -d= -f2)
    local PRIMARY_TAG="php${FULL_PHP}-c${COMP_VER}"
    local PUSH_ARGS=("-t" "${REPO}:$PRIMARY_TAG")

    for TAG in "${EXTRA_TAGS[@]}"; do
        PUSH_ARGS+=("-t" "${REPO}:${TAG}")
    done

    if [ -z "$FULL_PHP" ] || [ -z "$COMP_VER" ]; then
        echo "ERROR: Could not verify versions in $BUILD_ID"
        echo "PHP: '${FULL_PHP:-MISSING}'"
        echo "Composer: '${COMP_VER:-MISSING}'"
        echo "Aborting build to prevent wrong tags!"
        docker rmi "$BUILD_ID"
        exit 1
    fi

    echo "[${BUILD_ID}] Verified: PHP $FULL_PHP | Composer $COMP_VER"

    docker buildx build --push --provenance=true -f "$DOCKERFILE" "${PUSH_ARGS[@]}" .

    docker rmi "$BUILD_ID"
    echo "--- [${BUILD_ID}] Success ---"
    echo ""
}

build_image Dockerfile.c2.3.2 php8.1
build_image Dockerfile.c2.6.6
build_image Dockerfile.c2.8.2 php8.3
build_image Dockerfile.c2.8.10
build_image Dockerfile.c2.8.12
build_image Dockerfile.php8.4-c2.9.5
build_image Dockerfile.c2.9.5
build_image Dockerfile.php8.4-c2.10.2 php8.4
build_image Dockerfile.c2.10.2 latest php8.5
