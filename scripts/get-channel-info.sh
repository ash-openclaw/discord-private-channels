#!/bin/bash
# Get Discord channel information including permissions
# Usage: ./get-channel-info.sh --channel-id ID

set -e

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --channel-id)
      CHANNEL_ID="$2"
      shift 2
      ;;
    *)
      echo "Usage: $0 --channel-id CHANNEL_ID"
      exit 1
      ;;
  esac
done

if [[ -z "$CHANNEL_ID" ]]; then
  echo "Usage: $0 --channel-id CHANNEL_ID"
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

# Fetch channel info
RESPONSE=$(curl -s "https://discord.com/api/v10/channels/$CHANNEL_ID" \
  -H "Authorization: Bot $TOKEN")

# Check for errors
if echo "$RESPONSE" | grep -q '"code"'; then
  echo "Error fetching channel:"
  echo "$RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$RESPONSE"
  exit 1
fi

# Pretty print
echo "$RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$RESPONSE"
