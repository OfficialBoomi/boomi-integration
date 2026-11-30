#!/usr/bin/env bash
# List X.509 certificates deployed to runtimes that expire within N days.

source "$(dirname "$0")/boomi-common.sh"

usage() {
  cat >&2 <<'EOF'
Usage:
  bash scripts/boomi-cert-expiry.sh [--days N]

Lists X.509 certificates deployed to runtimes that expire within N days (default 30,
includes already-expired). Read-only. Prints certificate name, component ID, runtime,
environment, location, and expiration date as JSON.

PGP certificates and certificates not deployed to a runtime are not returned.
EOF
}

if wants_help "--days" "$@"; then usage; exit 0; fi

DAYS=30
while [[ $# -gt 0 ]]; do
  case "$1" in
    --days) [[ $# -ge 2 ]] || { echo "ERROR: --days requires a value." >&2; exit 1; }; DAYS="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done
[[ "$DAYS" =~ ^[0-9]+$ ]] || { echo "ERROR: --days must be a whole number." >&2; exit 1; }

load_env
require_env BOOMI_API_URL BOOMI_USERNAME BOOMI_API_TOKEN BOOMI_ACCOUNT_ID
require_tools curl jq

pages=$(mktemp); trap 'rm -f "$pages"' EXIT
body=$(jq -n --arg d "$DAYS" '{QueryFilter:{expression:{operator:"LESS_THAN_OR_EQUAL",property:"expirationBoundary",argument:[$d]}}}')
paginate_query "DeployedExpiredCertificate" "$body" "$pages"

jq -s '[.[][] | {certificateName, certificateId, containerName, environmentName, location, expirationDate}]' "$pages"
