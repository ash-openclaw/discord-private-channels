#!/bin/bash
# Add permissions to an existing Discord channel
# Usage: ./add-user-permissions.sh --channel-id ID --user-id UID --allow "1024,2048"

set -e

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --channel-id)
      CHANNEL_ID="$2"
      shift 2
      ;;
    --user-id)
      USER_ID="$2"
      shift 2
      ;;
    --role-id)
      ROLE_ID="$2"
      shift 2
      ;;
    --allow)
      ALLOW="$2"
      shift 2
      ;;
    --deny)
      DENY="$2"
      shift 2
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

# Validate
if [[ -z "$CHANNEL_ID" ]]; then
  echo "Usage: $0 --channel-id CHANNEL_ID (--user-id UID | --role-id RID) [--allow '1024,2048'] [--deny '8192']"
  exit 1
fi

if [[ -z "$USER_ID" && -z "$ROLE_ID" ]]; then
  echo "Error: Must specify either --user-id or --role-id"
  exit 1
fi

# Get token
if [[ -n "$DISCORD_BOT_TOKEN" ]]; then
  TOKEN="$DISCORD_BOT_TOKEN"
else
  TOKEN=$(grep -oP '(?<="token":")[^"]*' /data/agents/main/agent/auth-profiles.json 2>/dev/null || echo "")
fi

if [[ -z "$TOKEN" ]]; then
  echo "Error: Discord bot token not found. Set DISCORD_BOT_TOKEN."
  exit 1
fi

# Determine target (user or role)
if [[ -n "$USER_ID" ]]; then
  TARGET_ID="$USER_ID"
  TARGET_TYPE=1  # User
  TARGET_LABEL="user"
else
  TARGET_ID="$ROLE_ID"
  TARGET_TYPE=0  # Role
  TARGET_LABEL="role"
fi

# Build request
BODY="{\"type\":$TARGET_TYPE"
[[ -n "$ALLOW" ]] && BODY+=",\"allow\":\"$ALLOW\""
[[ -n "$DENY" ]] && BODY+=",\"deny\":\"$DENY\""
BODY+="}"

# Update permissions
RESPONSE=$(curl -s -X PUT "https://discord.com/api/v10/channels/$CHANNEL_ID/permissions/$TARGET_ID" \
  -H "Authorization: Bot $TOKEN" \
  -H "Content-Type: application/json" \
  -d "$BODY")

# Check response (empty response = success for this endpoint)
if [[ -n "$RESPONSE" ]]; then
  echo "Error updating permissions:"
  echo "$RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$RESPONSE"
  exit 1
fi

echo "✅ Updated permissions for $TARGET_LABEL $TARGET_ID"
echo "   Allow: ${ALLOW:-none}"
echo "   Deny: ${DENY:-none}"
