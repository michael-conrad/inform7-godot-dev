#!/usr/bin/env bash
# provision-inform.sh — idempotent provisioning of the pinned Inform toolchain
# (inform7 10.1.2 'Krypton' with the bundled inform6 6.41 and inblorb) into the
# gitignored .tools/inform/. Primary source: the Flathub flatpak com.inform7.IDE
# (stable — the newest official build), installed user-scope without runtime
# deps; fallback source: the sha256-pinned GitHub v10.1.2 release .deb.
# Mechanics follow the scripts/provision-godot.sh precedent: health check with
# restore, staging + atomic install, and a loud refusal before anything lands.
# The compiler is an offline fixture-producer only — artifacts are never
# committed (.gitignore covers .tools/). (issue inform7-godot-dev#17)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

I7_VER="10.1.2"
INFORM_DIR="${REPO_ROOT}/.tools/inform"
BIN_DIR="${INFORM_DIR}/bin"
INFORM_EXE="${BIN_DIR}/inform7"
# (no mktemp staging: every artifact write this script performs lands under the
# gitignored .tools/ tree — the .deb download and extraction stage inside the
# staging tree below, per spec SC-3's containment element)

# Fallback constants: the v10.1.2 release .deb (deterministic, sha256-pinned).
DEB_NAME="inform7-ide_2.0.0-1_amd64.deb"
DEB_URL="https://github.com/ganelson/inform/releases/download/v${I7_VER}/${DEB_NAME}"
DEB_SHA="2a238e3d2da7b583334cc2cfa4fd88eda6d44b83d8ba8117c0664e0740b6ac40"
FLATPAK_APP="com.inform7.IDE"

version_ok() { # exit 0 iff $1 reports the pinned toolchain version
  "$1" -version 2>/dev/null | grep -qF "inform7 version ${I7_VER}"
}

# --- R-2 health check ----------------------------------------------------------
if [ -f "$INFORM_EXE" ] && version_ok "$INFORM_EXE"; then
  echo "inform: present at ${I7_VER} (${INFORM_EXE}) — nothing to do"
  exit 0
fi
if [ -f "$INFORM_EXE" ]; then
  echo "inform: present but not ${I7_VER} — restoring"
fi

STAGING="${REPO_ROOT}/.tools/inform.staging.$$"
mkdir -p "${STAGING}/bin" "${STAGING}/share"
trap 'rm -rf "$STAGING"' EXIT

# --- R-1 primary source: the Flathub flatpak (user scope, no deps) -------------
stage_from_flatpak() {
  if ! command -v flatpak >/dev/null 2>&1; then
    echo "inform: flatpak CLI absent — falling back to ${DEB_NAME}"
    return 1
  fi
  echo "inform: ensuring Flathub app ${FLATPAK_APP} (user scope, no deps)"
  flatpak install --user --no-deps --noninteractive --or-update flathub "$FLATPAK_APP" || {
    echo "inform: flatpak install/update failed — falling back to ${DEB_NAME}"
    return 1
  }
  local FILES
  FILES="$(flatpak info --user --show-location "$FLATPAK_APP")/files"
  if [ ! -x "${FILES}/libexec/inform7-ide/inform7" ]; then
    echo "inform: flatpak app carries no compiler at libexec/inform7-ide/ — falling back to ${DEB_NAME}"
    return 1
  fi
  echo "inform: copying toolchain from ${FILES}"
  cp -a "${FILES}/libexec/inform7-ide/inform7" \
        "${FILES}/libexec/inform7-ide/inform6" \
        "${FILES}/libexec/inform7-ide/inblorb" "${STAGING}/bin/"
  cp -a "${FILES}/share/inform7-ide" "${STAGING}/share/"
}

# --- R-1 fallback source: the sha256-pinned .deb -------------------------------
stage_from_deb() {
  echo "inform: downloading ${DEB_URL}"
  curl -fL --retry 3 -o "${STAGING}/${DEB_NAME}" "$DEB_URL" || {
    echo "ERROR: download failed: ${DEB_URL}" >&2
    echo "Manual step: fetch the release .deb, verify sha256 ${DEB_SHA}," >&2
    echo "then place inform7/inform6/inblorb at ${BIN_DIR} and share/inform7-ide/ at ${INFORM_DIR}/share/." >&2
    exit 1
  }
  echo "inform: verifying sha256"
  echo "${DEB_SHA}  ${STAGING}/${DEB_NAME}" | sha256sum -c - || {
    echo "ERROR: sha256 mismatch for the pinned .deb — refusing to install." >&2
    exit 1
  }
  mkdir -p "${STAGING}/deb"
  dpkg-deb -x "${STAGING}/${DEB_NAME}" "${STAGING}/deb"
  local DEBBIN DEBDIR DEBSHARE
  DEBBIN="$(find "${STAGING}/deb" -type f -path '*/libexec/inform7-ide/inform7' | head -1)"
  DEBDIR="$(dirname "$DEBBIN")"
  DEBSHARE="$(find "${STAGING}/deb" -type d -path '*/share/inform7-ide' | head -1)"
  if [ -z "$DEBBIN" ] || [ -z "$DEBSHARE" ] || [ ! -f "${DEBDIR}/inform6" ] || [ ! -f "${DEBDIR}/inblorb" ]; then
    echo "ERROR: unexpected .deb layout — inform7/inform6/inblorb or share material missing." >&2
    exit 1
  fi
  echo "inform: copying toolchain from the .deb payload"
  cp -a "${DEBDIR}/inform7" "${DEBDIR}/inform6" "${DEBDIR}/inblorb" "${STAGING}/bin/"
  cp -a "$DEBSHARE" "${STAGING}/share/"
}

echo "inform: provisioning ${I7_VER} into ${INFORM_DIR}"
stage_from_flatpak || stage_from_deb

# --- R-2 install-time version check: fails BEFORE the install finalizes --------
if ! version_ok "${STAGING}/bin/inform7"; then
  echo "ERROR: staged toolchain is not ${I7_VER} — refusing install. Staged output:" >&2
  "${STAGING}/bin/inform7" -version >&2 || true
  exit 1
fi
chmod +x "${STAGING}/bin/inform7" "${STAGING}/bin/inform6" "${STAGING}/bin/inblorb"

# --- install: staging + atomic move (provision-godot.sh precedent) -------------
if [ -d "$INFORM_DIR" ]; then
  mv "$INFORM_DIR" "${INFORM_DIR}.old.$$"
fi
mv "$STAGING" "$INFORM_DIR"
if [ -d "${INFORM_DIR}.old.$$" ]; then
  rm -rf "${INFORM_DIR}.old.$$"
fi

echo "inform: provisioned (${INFORM_EXE})"
