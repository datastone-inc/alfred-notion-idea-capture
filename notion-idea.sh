#!/bin/bash
# notion-idea.sh — Create an Idea page in a Notion database
# Usage: notion-idea.sh "Title text" ["Body content"] ["Source value"]
#
# The optional 3rd arg sets the Source select property.
# Valid values: "Alfred !idea", "Alfred !clipidea", "Alfred !ideabox", "Manual"
# Default: "Alfred !idea"
#
# Configuration is read from ~/.config/alfred-notion-idea-capture/config
# See README.md for setup instructions.

set -euo pipefail

# --- Load configuration ---
CONFIG_FILE="${HOME}/.alfred-scripts/notion-idea.conf"

if [[ ! -f "$CONFIG_FILE" ]]; then
  osascript -e 'display notification "Run setup.sh first — config not found" with title "Idea Capture" subtitle "Setup Required"'
  exit 1
fi

# shellcheck source=/dev/null
source "$CONFIG_FILE"

# Validate required config
if [[ -z "${DATA_SOURCE_ID:-}" ]]; then
  osascript -e 'display notification "DATA_SOURCE_ID missing from config" with title "Idea Capture" subtitle "Setup Required"'
  exit 1
fi

if [[ -z "${KEYCHAIN_ACCOUNT:-}" || -z "${KEYCHAIN_SERVICE:-}" ]]; then
  KEYCHAIN_ACCOUNT="notion-alfred"
  KEYCHAIN_SERVICE="notion-alfred-token"
fi

# --- Retrieve token from macOS Keychain ---
NOTION_TOKEN=$(security find-generic-password -a "$KEYCHAIN_ACCOUNT" -s "$KEYCHAIN_SERVICE" -w 2>/dev/null)

if [[ -z "$NOTION_TOKEN" ]]; then
  osascript -e 'display notification "Notion token not found in Keychain" with title "Idea Capture" subtitle "Setup Required"'
  exit 1
fi

TITLE="${1:?Title is required}"
BODY="${2:-}"
SOURCE="${3:-Alfred !idea}"

# --- Sanitize text for AppleScript notifications ---
sanitize() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

# --- Build JSON payload ---
TITLE_JSON=$(printf '%s' "$TITLE" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))')

# Use configured property names (with PARA defaults)
PROP_TITLE="${PROP_TITLE:-Title}"
PROP_TYPE="${PROP_TYPE:-Type}"
PROP_TYPE_VALUE="${PROP_TYPE_VALUE:-Idea}"
PROP_SOURCE="${PROP_SOURCE:-Source}"
PROP_STATUS="${PROP_STATUS:-Status}"
PROP_STATUS_VALUE="${PROP_STATUS_VALUE:-Inbox}"

if [[ -n "$BODY" ]]; then
  # Notion API limits rich_text content to 2000 chars per block.
  # Use python3 to split long body text into multiple paragraph blocks.
  CHILDREN_JSON=$(printf '%s' "$BODY" | python3 -c '
import json, sys
text = sys.stdin.read()
blocks = []
# Split into 2000-char chunks
for i in range(0, len(text), 2000):
    chunk = text[i:i+2000]
    blocks.append({
        "object": "block",
        "type": "paragraph",
        "paragraph": {
            "rich_text": [{"text": {"content": chunk}}]
        }
    })
print(json.dumps(blocks))
')

  PAYLOAD=$(cat <<EOF
{
  "parent": { "data_source_id": "${DATA_SOURCE_ID}" },
  "properties": {
    "${PROP_TITLE}": {
      "title": [{ "text": { "content": ${TITLE_JSON} } }]
    },
    "${PROP_TYPE}": { "select": { "name": "${PROP_TYPE_VALUE}" } },
    "${PROP_SOURCE}": { "select": { "name": "${SOURCE}" } },
    "${PROP_STATUS}": { "status": { "name": "${PROP_STATUS_VALUE}" } }
  },
  "children": ${CHILDREN_JSON}
}
EOF
)
else
  PAYLOAD=$(cat <<EOF
{
  "parent": { "data_source_id": "${DATA_SOURCE_ID}" },
  "properties": {
    "${PROP_TITLE}": {
      "title": [{ "text": { "content": ${TITLE_JSON} } }]
    },
    "${PROP_TYPE}": { "select": { "name": "${PROP_TYPE_VALUE}" } },
    "${PROP_SOURCE}": { "select": { "name": "${SOURCE}" } },
    "${PROP_STATUS}": { "status": { "name": "${PROP_STATUS_VALUE}" } }
  }
}
EOF
)
fi

# --- Call Notion API ---
RESPONSE=$(curl -s -w "\n%{http_code}" \
  -X POST "https://api.notion.com/v1/pages" \
  -H "Authorization: Bearer ${NOTION_TOKEN}" \
  -H "Content-Type: application/json" \
  -H "Notion-Version: 2025-09-03" \
  -d "$PAYLOAD")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
RESPONSE_BODY=$(echo "$RESPONSE" | sed '$d')

if [[ "$HTTP_CODE" == "200" ]]; then
  osascript -e "display notification \"$(sanitize "${TITLE:0:60}")\" with title \"Idea Captured\" subtitle \"Saved to Notion Inbox\""
else
  ERROR=$(echo "$RESPONSE_BODY" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("message","Unknown error"))' 2>/dev/null || echo "HTTP $HTTP_CODE")
  osascript -e "display notification \"$(sanitize "${ERROR:0:80}")\" with title \"Capture Failed\" subtitle \"Error\""
  exit 1
fi
