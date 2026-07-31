#!/bin/bash -e

source "$(dirname $0)/functions.shlib"

NAME="martanne/abduco"
SOURCE="https://github.com/${NAME}"

INSTALLD="${HOME}/bin"
mkdir -p "${INSTALLD}"

VERSION_FILE="${INSTALLD}/abduco.version"
PREVIOUS="none"
if [[ -f "${VERSION_FILE}" ]]; then
    PREVIOUS=$(cat "${VERSION_FILE}")
fi

COMMITS_API="https://api.github.com/repos/${NAME}/commits"
LATEST_VERSION=$(
    curl -sL "${COMMITS_API}" |
        jq -r 'first(.[].sha)'
)

if [[ "${LATEST_VERSION}" != "${PREVIOUS}" ]]; then
    echo "Installing abduco with git rev ${LATEST_VERSION} (previous was ${PREVIOUS})"
else
    echo "abduco version ${LATEST_VERSION} is already installed"
    exit 0
fi

# get rid of the old version installed by homebrew
#
if brew list -1 | grep -q -s abduco; then
    echo "Uninstalling old version of abduco installed from homebrew"
    run brew uninstall abduco
fi

# download, build and install

WORKAREA=$(mktemp -d)
trap "rm -rf ${WORKAREA}" EXIT

cd "${WORKAREA}"
run git clone https://github.com/${NAME}.git
cd abduco
run ./configure --prefix="${HOME}" --mandir="${HOME}/.local/share/man" &&
    : cat config.mk &&
    run make &&
    run make install

echo "${LATEST_VERSION}" >"${VERSION_FILE}"
