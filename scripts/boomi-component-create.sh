#!/usr/bin/env bash
# Create a new component on the Boomi platform from a local XML file
# Usage: bash scripts/boomi-component-create.sh <file_path> [--branch NAME_OR_ID] [--allow-password-token] [--test-connection]

source "$(dirname "$0")/boomi-common.sh"

usage() {
  cat >&2 <<'EOF'
Usage:
  bash scripts/boomi-component-create.sh <file_path> [--branch NAME_OR_ID] [--allow-password-token]
  bash scripts/boomi-component-create.sh --test-connection

Creates a new component on the Boomi platform from a local component XML file.
Exits without writing if the XML already carries a component ID.

Arguments:
  <file_path>            Path to the component XML file to create.

Options:
  --branch <name|id>     Target branch (name or id). Defaults to the XML's
                         branchId, then BOOMI_DEFAULT_BRANCH_ID, then the
                         account default branch.
  --allow-password-token Create a REST Client connection whose password field
                         looks like a pulled secret token (128 lowercase hex).
  --test-connection      Verify platform credentials and exit.
  -h, --help             Show this help and exit.

Side effects: creates a component on the platform; writes the returned
component ID back into the local XML; updates local sync state.
EOF
}

# Answer --help before load_env, which needs a workspace .env.
if wants_help "--branch" "$@"; then usage; exit 0; fi

load_env
require_env BOOMI_API_URL BOOMI_USERNAME BOOMI_API_TOKEN BOOMI_ACCOUNT_ID
require_tools curl jq

# --- Parse args ---
FILE_PATH=""
TEST_CONN=false
BRANCH=""
ALLOW_PASSWORD_TOKEN=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --test-connection) TEST_CONN=true; shift ;;
    --branch)          BRANCH="$2"; shift 2 ;;
    --allow-password-token) ALLOW_PASSWORD_TOKEN=true; shift ;;
    -h|--help)         usage; exit 0 ;;
    -*)                echo "Unknown option: $1" >&2; usage; exit 1 ;;
    *)                 FILE_PATH="$1"; shift ;;
  esac
done

if $TEST_CONN; then
  test_connection
  exit 0
fi

if [[ -z "$FILE_PATH" ]]; then
  echo "ERROR: missing <file_path>." >&2
  usage
  exit 1
fi

if [[ ! -f "$FILE_PATH" ]]; then
  echo "ERROR: File not found: ${FILE_PATH}" >&2
  exit 1
fi

assert_no_password_token "$FILE_PATH" "$ALLOW_PASSWORD_TOKEN"
assert_not_certificate "$FILE_PATH"

COMPONENT_NAME="$(basename "$FILE_PATH" .xml)"

# --- Check if already created ---
existing_id=$(read_component_id "$FILE_PATH" 2>/dev/null || true)
if [[ -n "$existing_id" ]]; then
  echo "Component '${COMPONENT_NAME}' already exists with ID: ${existing_id}"
  exit 0
fi

# --- Stamp origin into local file (persists across future pushes) ---
stamp_origin_file "$FILE_PATH"

# --- Resolve branch ---
BRANCH_ID=$(resolve_effective_branch "$BRANCH" "$(detect_xml_branch "$FILE_PATH")")

# --- Prepare XML: blank ONLY the root component's own componentId for CREATE (keep nested references), inject branch if needed ---
prepared_xml=$(set_root_component_id "" < "$FILE_PATH")
if [[ -n "$BRANCH_ID" ]]; then
  prepared_xml=$(inject_branch_id "$prepared_xml" "$BRANCH_ID")
  echo "Creating component '${COMPONENT_NAME}' on branch ${BRANCH:-$BRANCH_ID}"
else
  echo "Creating component '${COMPONENT_NAME}' on the account default branch"
fi

# --- Create on platform ---
url="$(build_api_url "Component")"

# Body via tempfile + --data-binary; inline -d "$body" overflows ARG_MAX (small on MinGW) on large components.
body_file="$(mktemp)"
trap 'rm -f "$body_file"' EXIT
printf '%s' "$prepared_xml" > "$body_file"

boomi_api -X POST "$url" \
  -H "Accept: application/xml" \
  -H "Content-Type: application/xml" \
  --data-binary "@${body_file}"

# Trace off across response handling: a 4xx body can echo back a submitted password.
_xtrace_enabled=0
case $- in *x*) _xtrace_enabled=1 ;; esac
set +x

if [[ "$RESPONSE_CODE" != "200" && "$RESPONSE_CODE" != "201" ]]; then
  log_activity "component-create" "fail" "$RESPONSE_CODE" \
    "$(jq -cn --arg name "$COMPONENT_NAME" --arg file "$FILE_PATH" \
       --arg err "${RESPONSE_BODY:0:500}" \
       '{component_name: $name, file_path: $file, error: $err}')"
  echo "ERROR: Create failed (HTTP ${RESPONSE_CODE}): ${RESPONSE_BODY}" >&2
  exit 1
fi

report_response_branch "$RESPONSE_BODY" "$BRANCH_ID" "Create landed on"

# --- Extract component ID from response ---
component_id=$(echo "$RESPONSE_BODY" | xml_attr "componentId")
if [[ -z "$component_id" ]]; then
  echo "ERROR: No componentId in create response" >&2
  exit 1
fi

if (( _xtrace_enabled )); then set -x; fi

# --- Update local file with generated ID (when empty, stale, or absent) ---
set_root_component_id "$component_id" < "$FILE_PATH" > "${FILE_PATH}.tmp" && mv "${FILE_PATH}.tmp" "$FILE_PATH"

# Add version="1" if not present (newline-safe via awk)
if ! grep -q 'version="' "$FILE_PATH"; then
  awk -v id="$component_id" 'BEGIN{d=0} !d && sub("componentId=\"" id "\"","componentId=\"" id "\" version=\"1\""){d=1} 1' "$FILE_PATH" > "${FILE_PATH}.tmp" && mv "${FILE_PATH}.tmp" "$FILE_PATH"
fi

# Write branchId back into local XML so push/deploy can detect it
if [[ -n "$BRANCH_ID" ]] && ! grep -q 'branchId="' "$FILE_PATH"; then
  local_xml=$(cat "$FILE_PATH")
  inject_branch_id "$local_xml" "$BRANCH_ID" > "$FILE_PATH"
fi

if grep -q "componentId=\"${component_id}\"" "$FILE_PATH"; then
  echo "Updated local file with componentId: ${component_id}"
else
  echo "WARNING: Could not stamp componentId into ${FILE_PATH}; sync state holds the ID (${component_id})." >&2
fi

# --- Write sync state ---
content_hash=$(hash_file "$FILE_PATH")
write_sync_state "$component_id" "$FILE_PATH" "$content_hash" "$BRANCH_ID"

log_activity "component-create" "success" "$RESPONSE_CODE" \
  "$(jq -cn --arg name "$COMPONENT_NAME" --arg id "$component_id" \
     --arg file "$FILE_PATH" --arg branch "${BRANCH_ID:-account-default}" \
     '{component_name: $name, component_id: $id, file_path: $file, branch: $branch}')"
echo "SUCCESS: Component '${COMPONENT_NAME}' created with ID: ${component_id}"
