# Blitz Panel Docker

Docker deployment for [Blitz Panel](https://github.com/ReturnFI/Blitz) - A management panel for Hysteria2 proxy servers.

## Features

- Complete Docker containerization
- MongoDB integration
- Multi-architecture support (amd64/arm64)
- Coolify-ready deployment
- Health checks included

## Quick Start

### Prerequisites

- Docker & Docker Compose
- A domain name (for production)

### Deployment

1. Clone this repository:
```bash
git clone <your-repo-url>
cd blitz-panel-docker
```

2. Create environment file:
```bash
cp .env.example .env
```

3. Edit `.env` with your settings:
```env
DOMAIN=your-domain.com
ADMIN_USERNAME=admin
ADMIN_PASSWORD=your-secure-password
API_TOKEN=your-random-api-token
```

4. Start the services:
```bash
docker-compose up -d
```

5. Access the panel at `http://localhost:28260/panel`

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `TARGETARCH` | Architecture (amd64/arm64) | `amd64` |
| `PORT` | Web panel port | `28260` |
| `DOMAIN` | Your domain name | `localhost` |
| `DEBUG` | Enable debug mode | `false` |
| `ADMIN_USERNAME` | Admin username | `admin` |
| `ADMIN_PASSWORD` | Admin password | **required** |
| `API_TOKEN` | API authentication token | **required** |
| `EXPIRATION_MINUTES` | Session expiration | `60` |
| `ROOT_PATH` | URL path prefix | `panel` |
| `DECOY_PATH` | Optional decoy site path | - |

## Coolify Deployment

1. Push this repository to GitHub/GitLab
2. In Coolify, create a new service → Docker Compose
3. Connect your repository
4. Add environment variables in Coolify's UI
5. Deploy

## Architecture

```
┌─────────────────┐     ┌─────────────────┐
│  Blitz Panel    │────▶│    MongoDB      │
│  (Port 28260)   │     │  (Port 27017)   │
└─────────────────┘     └─────────────────┘
```

## Volumes

- `blitz-data` - Application data
- `blitz-config` - Configuration files
- `mongodb-data` - Database storage

## License

This Docker configuration is provided as-is. Blitz Panel is licensed under [GPL-3.0](https://github.com/ReturnFI/Blitz/blob/main/LICENSE).
