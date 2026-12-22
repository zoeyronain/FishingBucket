# Docker Deployment Guide

You can run both the API/Bot (`fishingbucket`) and the Dashboard (`fishingbucket-website`) as Docker containers, either together using Docker Compose or separately.

---

## 1. Running Both with Docker Compose (Recommended)

From this directory (`/path/to/FishingBucket`):

1. **Verify `.env` settings**:
   Ensure `CONFIG_PATH`, `DATA_PATH`, `RUNTIME_PATH`, and `WEBSITE_PATH` point to your desired locations:
   ```env
   CONFIG_PATH=/path/to/FishingBucket/config/config.json
   DATA_PATH=/path/to/FishingBucket/data/
   RUNTIME_PATH=/path/to/FishingBucket/runtime
   TZ=America/Chicago
   api_port=5005

   # Dashboard
   WEBSITE_PATH=/path/to/FishingBucketWebsite
   DASHBOARD_PORT=3000
   DASHBOARD_ORIGIN=https://proxy.example.com
   ```

2. **Build and start both containers**:
   ```bash
   docker compose up -d --build
   ```

3. **Check status**:
   ```bash
   docker compose ps
   docker compose logs -f
   ```

4. **Stop containers**:
   ```bash
   docker compose down
   ```

---

## 2. Running Services Individually

### API & Bot Only
```bash
docker compose up -d --build fishingbucket
```

### Dashboard Only
```bash
docker compose up -d --build dashboard
```
Or directly from the `FishingBucketWebsite` folder:
```bash
cd /path/to/FishingBucketWebsite
docker compose up -d --build
```

---

## 3. Network Ports & Reverse Proxy

| Service | Container Port | Default Host Port | Configured Domain |
|---|---|---|---|
| **API Server** | `5005` | `5005` | `https://api.example.com` |
| **Dashboard** | `3000` | `3000` | `https://proxy.example.com` |

Your reverse proxy (Caddy / Nginx) can forward:
- `https://api.example.com` -> `http://127.0.0.1:5005`
- `https://proxy.example.com` -> `http://127.0.0.1:3000`
