#!/usr/bin/env bash
# provision-godot.sh — idempotent provisioning of the vendored Godot environment.
# Adapted from mukunum-akisuwok-mayuk (the numbers game) scripts/provision-godot.sh:
# same 4.8-stable binary pin + gdmcp CLI pin + atomic-install mechanics; plugin
# delivery added for this repo (godot_mcp editor plugin clone phase).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# --- Godot 4.8-stable editor binary -> .godotengine/ --------------------------
GODOT_VER="4.8-stable"
GODOT_BIN="Godot_v${GODOT_VER}_linux.x86_64"
GODOT_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VER}/${GODOT_BIN}.zip"
# sha256 of this exact asset, verified live 2026-12-11 in mukunum-akisuwok-mayuk
# (docs/godotengine-directory.md, issue #71 record); recompute-verified on provision.
GODOT_SHA="df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893"
GODOT_DIR="${REPO_ROOT}/.godotengine"
GODOT_EXE="${GODOT_DIR}/${GODOT_BIN}"

provision_godot() {
  if [ -f "$GODOT_EXE" ] && "$GODOT_EXE" --version 2>/dev/null | grep -qE '^4\.8\.stable(\.|$)'; then
    echo "godot: present at ${GODOT_VER} (${GODOT_EXE})"; return 0
  fi
  if [ -f "$GODOT_EXE" ]; then echo "godot: present but not ${GODOT_VER} — restoring"; fi
  echo "godot: downloading ${GODOT_URL}"
  curl -fL --retry 3 -o "${TMP}/${GODOT_BIN}.zip" "$GODOT_URL" || {
    echo "ERROR: download failed: ${GODOT_URL}" >&2
    echo "Manual step: download the zip, extract ${GODOT_BIN}, place at ${GODOT_EXE}, chmod +x." >&2
    exit 1
  }
  echo "godot: verifying sha256" 
  echo "${GODOT_SHA}  ${TMP}/${GODOT_BIN}.zip" | sha256sum -c - || {
    echo "ERROR: sha256 mismatch for the pinned editor asset — refusing to install." >&2; exit 1
  }
  local staging="${GODOT_DIR}.staging.$$"
  mkdir -p "$staging"
  unzip -o -q "${TMP}/${GODOT_BIN}.zip" -d "$staging/"
  mkdir -p "$GODOT_DIR"
  mv "$staging/${GODOT_BIN}" "$GODOT_EXE.tmp.$$"
  mv "$GODOT_EXE.tmp.$$" "$GODOT_EXE"   # atomic move into place
  rm -rf "$staging"
  chmod +x "$GODOT_EXE"
  echo "godot: provisioned (${GODOT_EXE})"
}

# --- gdmcp CLI (Godot MCP Native companion) v1.0.8 -> .tools/gdmcp/bin/ -------
GDMCP_VER="1.0.8"
GDMCP_TARGET="x86_64-unknown-linux-gnu"
GDMCP_URL="https://github.com/yurineko73/Godot-MCP-Native/releases/download/v${GDMCP_VER}/gdmcp-${GDMCP_VER}-${GDMCP_TARGET}.zip"
GDMCP_BIN_DIR="${REPO_ROOT}/.tools/gdmcp/bin"
GDMCP_EXE="${GDMCP_BIN_DIR}/gdmcp"

gdmcp_version() {
  local v; v="$("$1" --version 2>/dev/null | head -1)" || return 1
  [ "$v" = "gdmcp ${GDMCP_VER}" ]
}

provision_gdmcp() {
  if [ -f "$GDMCP_EXE" ] && gdmcp_version "$GDMCP_EXE"; then
    echo "gdmcp: present at ${GDMCP_VER} (${GDMCP_EXE})"; return 0
  fi
  if [ -f "$GDMCP_EXE" ]; then echo "gdmcp: present but not ${GDMCP_VER} — restoring"; fi
  echo "gdmcp: downloading ${GDMCP_URL}"
  curl -fL --retry 3 -o "${TMP}/gdmcp.zip" "$GDMCP_URL" || {
    echo "ERROR: download failed: ${GDMCP_URL}" >&2
    echo "Manual step: upstream CLI Tools tab, place binary at ${GDMCP_EXE}, chmod +x." >&2
    exit 1
  }
  local staging="${GDMCP_BIN_DIR}.staging.$$"
  mkdir -p "$staging"
  unzip -o -q "${TMP}/gdmcp.zip" -d "$staging/"
  mkdir -p "$GDMCP_BIN_DIR"
  mv "$(find "$staging" -type f -name gdmcp | head -1)" "${GDMCP_BIN_DIR}/gdmcp.tmp.$$"
  mv "${GDMCP_BIN_DIR}/gdmcp.tmp.$$" "$GDMCP_EXE"
  rm -rf "$staging"
  chmod +x "$GDMCP_EXE"
  echo "gdmcp: provisioned (${GDMCP_EXE})"
}

# --- godot_mcp editor plugin v1.0.8 -> dev/addons/godot_mcp/ ------------------
PLUGIN_REF="v1.0.8"
PLUGIN_URL="https://github.com/yurineko73/Godot-MCP-Native"
PLUGIN_DIR="${REPO_ROOT}/dev/addons/godot_mcp"

plugin_healthy() {
  [ -f "$PLUGIN_DIR/plugin.cfg" ] && grep -q '^version="1.0.8"' "$PLUGIN_DIR/plugin.cfg"
}

provision_plugin() {
  if plugin_healthy; then echo "godot_mcp: present at ${PLUGIN_REF} (${PLUGIN_DIR})"; return 0; fi
  if [ -f "$PLUGIN_DIR/plugin.cfg" ]; then echo "godot_mcp: present but not ${PLUGIN_REF} — restoring"; fi
  # local-source escape hatch (e.g. the numbers game's vendored copy):
  if [ -n "${PLUGIN_LOCAL_SOURCE:-}" ] && [ -d "${PLUGIN_LOCAL_SOURCE}" ]; then
    echo "godot_mcp: copying from PLUGIN_LOCAL_SOURCE=${PLUGIN_LOCAL_SOURCE}"
    rm -rf "$PLUGIN_DIR"; mkdir -p "$PLUGIN_DIR.staging.$$"
    cp -a "${PLUGIN_LOCAL_SOURCE}/." "$PLUGIN_DIR.staging.$$/"
  else
    echo "godot_mcp: cloning ${PLUGIN_URL} at ${PLUGIN_REF}"
    rm -rf "${TMP}/mcp-native"
    git clone --quiet --depth 1 --branch "${PLUGIN_REF}" "$PLUGIN_URL" "${TMP}/mcp-native" || {
      echo "ERROR: plugin clone failed. Fallbacks: PLUGIN_LOCAL_SOURCE=<dir with plugin.cfg> (vendored copy), or manual download." >&2
      exit 1
    }
    mkdir -p "$PLUGIN_DIR.staging.$$"
    cp -a "${TMP}/mcp-native/addons/godot_mcp/." "$PLUGIN_DIR.staging.$$/"
  fi
  grep -q '^version="1.0.8"' "$PLUGIN_DIR.staging.$$/plugin.cfg" || {
    echo "ERROR: staged plugin is not 1.0.8 — refusing install." >&2; exit 1
  }
  mv "$PLUGIN_DIR.staging.$$" "$PLUGIN_DIR"   # atomic dir move
  echo "godot_mcp: provisioned (${PLUGIN_DIR})"
}

provision_godot
provision_gdmcp
provision_plugin
echo "provision complete."
