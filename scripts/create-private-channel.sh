#!/bin/bash
# Create a Discord private channel with granular permission overwrites
# Usage: ./create-private-channel.sh --guild-id ID --name "channel" --allow-users "UID1,UID2"

set -e

# Defaults
DENY_EVERYONE=true
ALLOW_USERS=""
ALLOW_ROLES=""
TOPIC=""
CATEGORY=""

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --guild-id)
      GUILD_ID="$2"
      shift 2
      ;;
    --name)
      NAME="$2"
      shift 2
      ;;
    --allow-users)
      ALLOW_USERS="$2"
      shift 2
      ;;
    --allow-roles)
      ALLOW_ROLES="$2"
      shift 2
      ;;
    --deny-everyone)
      DENY_EVERYONE=true
      shift
      ;;
    --topic)
      TOPIC="$2"
      shift 2
      ;;
    --category)
      CATEGORY="$2"
      shift 2
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

# Validate required args
if [[ -z "$GUILD_ID" || -z "$NAME" ]]; then
  echo "Usage: $0 --guild-id GUILD_ID --name channel-name [--allow-users UID1,UID2] [--allow-roles RID1,RID2] [--deny-everyone] [--topic 'Description'] [--category CAT_ID]"
  exit 1
fi

# Get bot token from OpenClaw config or env
if [[ -n "$DISCORD_BOT_TOKEN" ]]; then
  TOKEN="$DISCORD_BOT_TOKEN"
else
  # Try to extract from OpenClaw config
  TOKEN=$(grep -oP '(?<="token":")[^"]*' /data/agents/main/agent/auth-profiles.json 2>/dev/null || echo "")
fi

if [[ -z "$TOKEN" ]]; then
  echo "Error: Discord bot token not found. Set DISCORD_BOT_TOKEN or ensure OpenClaw config has discord token."
  exit 1
fi

# Build permission overwrites JSON
OVERWRITES="["

# Deny everyone if requested
if [[ "$DENY_EVERYONE" == "true" ]]; then
  OVERWRITES+="{\"id\":\"$GUILD_ID\",\"type\":0,\"deny\":\"1024\"}"
fi

# Allow specific users
if [[ -n "$ALLOW_USERS" ]]; then
  [[ "$OVERWRITES" != "[" ]] && OVERWRITES+=","
  IFS=',' read -ra USERS <<< "$ALLOW_USERS"
  for i in "${!USERS[@]}"; do
    [[ $i -gt 0 ]] && OVERWRITES+=","
    OVERWRITES+="{\"id\":\"${USERS[$i]}\",\"type\":1,\"allow\":\"1024,2048\"}"
  done
fi

# Allow specific roles
if [[ -n "$ALLOW_ROLES" ]]; then
  [[ "$OVERWRITES" != "[" ]] && OVERWRITES+=","
  IFS=',' read -ra ROLES <<< "$ALLOW_ROLES"
  for i in "${!ROLES[@]}"; do
    [[ $i -gt 0 ]] && OVERWRITES+=","
    OVERWRITES+="{\"id\":\"${ROLES[$i]}\",\"type\":0,\"allow\":\"1024,2048\"}"
  done
fi

OVERWRITES+="]"

# Build request body
BODY="{\"name\":\"$NAME\",\"type\":0,\"permission_overwrites\":$OVERWRITES"
[[ -n "$TOPIC" ]] && BODY+=",\"topic\":\"$TOPIC\""
[[ -n "$CATEGORY" ]] && BODY+=",\"parent_id\":\"$CATEGORY\""
BODY+="}"

# Create channel
RESPONSE=$(curl -s -X POST "https://discord.com/api/v10/guilds/$GUILD_ID/channels" \
  -H "Authorization: Bot $TOKEN" \
  -H "Content-Type: application/json" \
  -d "$BODY")

# Check for errors
if echo "$RESPONSE" | grep -q '"code"'; then
  echo "Error creating channel:"
  echo "$RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$RESPONSE"
  exit 1
fi

# Extract and display channel ID
CHANNEL_ID=$(echo "$RESPONSE" | grep -oP '(?<="id":")[0-9]+' | head -1)
CHANNEL_NAME=$(echo "$RESPONSE" | grep -oP '(?<="name":")[^"]+' | head -1)

echo "✅ Created private channel: #$CHANNEL_NAME"
echo "📋 Channel ID: $CHANNEL_ID"
echo "🔗 URL: https://discord.com/channels/$GUILD_ID/$CHANNEL_ID"
