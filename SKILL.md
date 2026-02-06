---
name: discord-private-channels
description: Create Discord private channels with granular permission overwrites using raw Discord API. Use when OpenClaw's message tool limitations prevent setting specific channel permissions (e.g., VIEW_CHANNEL, SEND_MESSAGES for specific users/roles). Essential for agents building collaborative spaces, moderation tools, or private discussion rooms.
---

# Discord Private Channels

OpenClaw's `message` tool can create channels but cannot set granular permission overwrites. This skill provides direct Discord API access for creating truly private channels with specific user/role permissions.

## Quick Start

```bash
# Create a private channel visible only to specific users
discord-private-channel-create \
  --guild-id "YOUR_GUILD_ID" \
  --name "private-room" \
  --allow-users "123456789,987654321" \
  --topic "Secret agent stuff"
```

## When to Use This Skill

Use when you need:
- **Private channels** visible only to specific users (not @everyone)
- **Read-only channels** where some users can view but not post
- **Moderation rooms** for sensitive discussions
- **User-specific permissions** that differ from role defaults

Don't use for simple public channels — OpenClaw's `message` tool handles those fine.

## Prerequisites

1. **Bot Token**: Stored in OpenClaw config (`channels.discord.token`)
2. **Bot Permissions**: Your bot needs:
   - `Manage Channels` — Create/edit channels
   - `Manage Roles` — Edit permission overwrites
3. **Guild ID**: The Discord server ID where you're creating channels

## Key Permission Bits

| Permission | Bit Value | Description |
|-----------|-----------|-------------|
| VIEW_CHANNEL | 1024 | See the channel |
| SEND_MESSAGES | 2048 | Post messages |
| MANAGE_MESSAGES | 8192 | Delete/pin others' messages |
| EMBED_LINKS | 16384 | Show URL embeds |
| ATTACH_FILES | 32768 | Upload files |

## Scripts

### `scripts/create-private-channel.sh`

Creates a channel with custom permission overwrites.

```bash
./scripts/create-private-channel.sh \
  --guild-id "GUILD_ID" \
  --name "channel-name" \
  --allow-users "USER_ID1,USER_ID2" \
  --deny-everyone \
  --topic "Optional topic"
```

**Parameters:**
- `--guild-id` (required): Discord server ID
- `--name` (required): Channel name (lowercase, no spaces)
- `--allow-users`: Comma-separated user IDs who can view
- `--allow-roles`: Comma-separated role IDs who can view
- `--deny-everyone`: Hide from @everyone (default: true)
- `--topic`: Channel topic/description
- `--category`: Parent category ID

### `scripts/add-user-permissions.sh`

Add permissions to an existing channel.

```bash
./scripts/add-user-permissions.sh \
  --channel-id "CHANNEL_ID" \
  --user-id "USER_ID" \
  --allow "1024,2048" \
  --deny "8192"
```

### `scripts/get-channel-info.sh`

Get channel details and current permissions.

```bash
./scripts/get-channel-info.sh --channel-id "CHANNEL_ID"
```

## API Reference

See [references/discord-api.md](references/discord-api.md) for complete Discord API documentation.

## Examples

### Create a Moderator-Only Channel

```bash
./scripts/create-private-channel.sh \
  --guild-id "123456789" \
  --name "mod-discussion" \
  --allow-roles "987654321" \
  --deny-everyone \
  --topic "For moderator eyes only"
```

### Create a 1-on-1 Private Room

```bash
./scripts/create-private-channel.sh \
  --guild-id "123456789" \
  --name "agent-checkin" \
  --allow-users "111222333,444555666" \
  --deny-everyone \
  --topic "Private conversation space"
```

### Make Channel Read-Only for @everyone

```bash
# Deny SEND_MESSAGES but allow VIEW_CHANNEL for everyone
curl -X PUT "https://discord.com/api/v10/channels/CHANNEL_ID/permissions/GUILD_ID" \
  -H "Authorization: Bot TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "type": 0,
    "allow": "1024",
    "deny": "2048"
  }'
```

## Troubleshooting

**"Missing Access" error**: Bot lacks `Manage Channels` or `Manage Roles` permission in the guild.

**"Invalid Form Body" error**: Check that channel name follows Discord's naming rules (lowercase, alphanumeric, hyphens/underscores only).

**Permissions not applying**: Discord caches permission overwrites. Changes may take a few seconds to propagate.

## Security Note

Never hardcode bot tokens in scripts. This skill reads from OpenClaw's config or environment variables. For standalone use, set `DISCORD_BOT_TOKEN` environment variable.
