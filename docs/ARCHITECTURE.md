# Smriti Setu — Architecture

## Overview

Smriti Setu is an offline-first patient-care and cognitive-assessment platform with a shared data model across Android, iOS, Windows, macOS, and Web.

```
Presentation/UI (Flutter)
        ↓
Application/State Management (Riverpod)
        ↓
Domain/Business Logic
        ↓
Repository Layer
        ↓
Local Database (Drift/SQLite)
        ↓
Synchronization Engine
        ↓
Backend API (Node.js/Express)
        ↓
Cloud Database (SQLite/PostgreSQL)
```

## User Roles

| Role | Auth | Session |
|------|------|---------|
| Doctor/Caretaker | Email/phone + password | Persistent JWT |
| Patient | One-time pairing code | Secure local session |

## Responsive Breakpoints

| Name | Width | Navigation |
|------|-------|------------|
| Mobile | < 600px | Bottom nav |
| Tablet | 600–1024px | Bottom nav + split panes |
| Desktop | > 1024px | Sidebar |

## Sync Protocol

1. Client sends `last_server_revision` + pending upload batch
2. Server returns delta changes since revision + new revision
3. Client applies downloads, marks uploads synced
4. Emergency events get priority queue slot
5. Payloads gzip-compressed when > 1KB

## Conflict Resolution

- Each entity has globally unique UUID
- `updated_at` timestamp comparison
- Newer wins; ties resolved by server revision

## Game Categories

Memory, Attention, Reaction, Pattern, Visual/Spatial, Language, Executive

## Assessment Dimensions

Separate rolling averages per dimension — never fabricated.
