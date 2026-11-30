# semantic-pointer — nimagent Wiki Web Interface

Serveur HTTP standalone qui rend le `.codebase-wiki/` en HTML thème sombre,
avec authentification JWT + SQLite et proxy vers le gateway nimagent.

## Lancer

```bash
cd /home/quentin/Work/nim/nimagent_lib
nim c -r web/site/semantic-pointer/server.nim
```

Accès : http://localhost:9777/wiki

## Routes

| Route | Auth | Description |
|-------|------|-------------|
| GET /wiki | ❌ | Index wiki |
| GET /wiki/entities/:id | ❌ | Page entité |
| POST /auth/register | ❌ | Créer compte |
| POST /auth/login | ❌ | Obtenir token |
| GET /auth/me | ✅ | Profil |
| POST /api/agent/* | ✅ | Proxy gateway (chat, run) |
| GET /api/admin/stats | ✅ | Stats admin |

## Systemd

```bash
sudo cp web/site/semantic-pointer/semantic-pointer.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now semantic-pointer
```

## Setup admin

```bash
./web/site/semantic-pointer/admin_setup create-admin --username admin --password secret
```
