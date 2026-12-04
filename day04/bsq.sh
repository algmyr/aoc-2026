#!/usr/bin/env bash
set -euo pipefail

BUILD="${BUILD:-release}"
BUILD_DIR="cppbuild"
PATCH_FILE="why_is_your_makefile_garbage.patch"

CMD="$1"
shift 1

case "${CMD}" in
  build)
    SRC="${1:-main.bsq}"
    node ~/jj/BosqueCore/bin/src/cmd/bosque.js "${SRC}"

    if [[ ! -d "${BUILD_DIR}" ]]; then
      mkdir -p "${BUILD_DIR}"
    fi

    if [[ ! -f "${BUILD_DIR}/Makefile" ]]; then
      if [[ ! -f "${PATCH_FILE}" ]]; then
        echo "Missing ${PATCH_FILE} — put the patch in the file" >&2
        exit 1
      fi
      cp cppout/Makefile "${BUILD_DIR}/Makefile"
      patch "${BUILD_DIR}/Makefile" < "${PATCH_FILE}"
    fi

    rsync -rc --delete \
      --exclude='obj/' \
      --exclude='app' \
      --exclude='Makefile' \
      cppout/ "${BUILD_DIR}/"

    make -j"$(nproc)" BUILD="${BUILD}" -f "${BUILD_DIR}/Makefile"
    ;;
  clean)
    rm -rf "${BUILD_DIR}"
    ;;
  run)
    if [[ ! -f "${BUILD_DIR}/app" ]]; then
      echo "Build the project first with: ${0} build" >&2
      exit 1
    fi
    "${BUILD_DIR}/app" "$@"
    ;;
  *)
    echo "Usage: ${0} {build [file.bsq]|clean}" >&2
    exit 1
    ;;
esac
