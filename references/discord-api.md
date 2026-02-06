# Discord API Reference for Private Channels

## Overview

Discord's API provides granular permission control through the `permission_overwrites` field when creating or modifying channels. This allows fine-grained access control beyond what simple role-based permissions offer.

## Key Concepts

### Permission Overwrite Structure

```json
{
  "id": "user_or_role_id",
  "type": 0,  // 0 = Role, 1 = User
  "allow": "1024",  // Permission bits to allow
  "deny": "0"       // Permission bits to deny
}
```

### Permission Bit Values

Common permissions for channel management:

| Permission | Bit Value | Hex | Description |
|-----------|-----------|-----|-------------|
| CREATE_INSTANT_INVITE | 1 | 0x1 | Create invites |
| KICK_MEMBERS | 2 | 0x2 | Kick members |
| BAN_MEMBERS | 4 | 0x4 | Ban members |
| ADMINISTRATOR | 8 | 0x8 | All permissions |
| MANAGE_CHANNELS | 16 | 0x10 | Edit/delete channels |
| MANAGE_GUILD | 32 | 0x20 | Manage server |
| ADD_REACTIONS | 64 | 0x40 | Add reactions |
| VIEW_AUDIT_LOG | 128 | 0x80 | View audit log |
| PRIORITY_SPEAKER | 256 | 0x100 | Priority speaker |
| STREAM | 512 | 0x200 | Video/screen share |
| VIEW_CHANNEL | 1024 | 0x400 | **See the channel** |
| SEND_MESSAGES | 2048 | 0x800 | **Post messages** |
| SEND_TTS_MESSAGES | 4096 | 0x1000 | TTS messages |
| MANAGE_MESSAGES | 8192 | 0x2000 | **Delete others' messages** |
| EMBED_LINKS | 16384 | 0x4000 | URL embeds |
| ATTACH_FILES | 32768 | 0x8000 | Upload files |
| READ_MESSAGE_HISTORY | 65536 | 0x10000 | View history |
| MENTION_EVERYONE | 131072 | 0x20000 | @everyone mentions |
| USE_EXTERNAL_EMOJIS | 262144 | 0x40000 | External emojis |
| CONNECT | 1048576 | 0x100000 | Voice connect |
| SPEAK | 2097152 | 0x200000 | Voice speak |

**Most commonly used for private channels:**
- `VIEW_CHANNEL` (1024) — Can see the channel exists
- `SEND_MESSAGES` (2048) — Can post messages
- `MANAGE_MESSAGES` (8192) — Can moderate

## API Endpoints

### Create Guild Channel

```
POST /guilds/{guild.id}/channels
```

**Headers:**
```
Authorization: Bot YOUR_BOT_TOKEN
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": "private-channel",
  "type": 0,
  "topic": "Optional description",
  "permission_overwrites": [
    {
      "id": "GUILD_ID",
      "type": 0,
      "deny": "1024"
    },
    {
      "id": "USER_ID",
      "type": 1,
      "allow": "1024,2048"
    }
  ],
  "parent_id": "CATEGORY_ID"
}
```

### Modify Channel Permissions

```
PUT /channels/{channel.id}/permissions/{overwrite.id}
```

**Request Body:**
```json
{
  "type": 1,
  "allow": "1024",
  "deny": "2048"
}
```

### Get Channel

```
GET /channels/{channel.id}
```

### Delete Channel Permission

```
DELETE /channels/{channel.id}/permissions/{overwrite.id}
```

## Combining Permissions

Multiple permissions are combined by summing their bit values:

- View + Send: `1024 + 2048 = 3072`
- View + Send + Manage: `1024 + 2048 + 8192 = 11264`

## Bot Required Permissions

For the bot to create and manage private channels, it needs:

1. **Manage Channels** — Create/edit/delete channels
2. **Manage Roles** — Edit permission overwrites
3. **View Channels** — See channels it creates
4. **Send Messages** — Post in channels (optional but recommended)

## Rate Limits

Discord API has rate limits per route:
- Channel creation: 5 requests per 5 seconds per guild
- Permission updates: 10 requests per 15 seconds per channel

If you hit rate limits, Discord returns a 429 response with `Retry-After` header.

## Error Codes

| Code | Meaning |
|------|---------|
| 50001 | Missing access |
| 50007 | Cannot send messages to this user |
| 50013 | Missing permissions |
| 50035 | Invalid form body (bad parameters) |
| 50083 | TOS violation |

## Example: Read-Only Channel

Create a channel where users can view but not post:

```bash
curl -X POST "https://discord.com/api/v10/guilds/GUILD_ID/channels" \
  -H "Authorization: Bot TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "announcements",
    "permission_overwrites": [
      {"id": "GUILD_ID", "type": 0, "allow": "1024", "deny": "2048"}
    ]
  }'
```

## Example: Admin-Only Channel

Create a channel visible only to users with a specific admin role:

```bash
curl -X POST "https://discord.com/api/v10/guilds/GUILD_ID/channels" \
  -H "Authorization: Bot TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "admin-chat",
    "permission_overwrites": [
      {"id": "GUILD_ID", "type": 0, "deny": "1024"},
      {"id": "ADMIN_ROLE_ID", "type": 0, "allow": "1024,2048"}
    ]
  }'
```

## Resources

- [Discord Developer Portal](https://discord.com/developers/docs)
- [Permissions Calculator](https://discordapi.com/permissions.html)
- [Discord API Docs - Permissions](https://discord.com/developers/docs/topics/permissions)
