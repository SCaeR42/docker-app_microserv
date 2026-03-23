# Микросервисное приложение с Docker

## Обзор проекта

Данный проект представляет собой микросервисное веб-приложение, упакованное в Docker контейнеры. Приложение состоит из трёх основных сервисов:

| Сервис | Описание | Порт |
|--------|----------|------|
| **users-api** | REST API для управления пользователями (NestJS) | 3000 |
| **documents-api** | REST API для управления документами (NestJS) | 3002 |
| **dashboard-ui** | Веб-интерфейс пользователя (React + Nginx) | 3001 |

### Архитектура

```
┌─────────────────────────────────────────────────────────────┐
│                     Docker Network                          │
│                     (app_network)                           │
│  ┌─────────────┐  ┌─────────────┐  ┌──────────────────────┐ │
│  │ users-api   │  │documents-api│  │   dashboard-ui       │ │
│  │   :3000     │  │    :3002    │  │      :80             │ │
│  └──────┬──────┘  └──────┬──────┘  └────────┬─────────────┘ │
│         │                │                  │               │
│  ┌──────┴──────┐  ┌──────┴────────┐         │               │
│  │postgres-    │  │postgres-      │         │               │
│  │users:5432   │  │documents:5432 │         │               │
│  └─────────────┘──┴───────────────┘─────────┘               │
└─────────────────────────────────────────────────────────────┘
```

## Требования

- Docker Engine 20.10+
- Docker Compose 2.0+

### Доступ к сервисам

После успешного запуска:

| Сервис | URL |
|--------|-----|
| Dashboard UI | http://localhost:3001 |
| Users API | http://localhost:3000 |
| Users health-check | http://localhost:3000/users/health-check |
| Documents API | http://localhost:3002 |
| Documents health-check | http://localhost:3002/documents/health-check |


## Быстрый старт

### 1. Сборка и запуск всех сервисов

```bash
# Сборка и запуск всех контейнеров
docker-compose up -d --build
```

### 2. Проверка статуса сервисов

```bash
# Просмотр запущенных контейнеров
docker-compose ps

# Просмотр логов всех сервисов
docker-compose logs -f

# Просмотр логов конкретного сервиса
docker-compose logs -f users-api
docker-compose logs -f documents-api
docker-compose logs -f dashboard-ui
```

### 3. Запуск с использованием Dockerfile

Вы также можете собрать и запустить каждый сервис отдельно, используя его Dockerfile.

#### users-api

```bash
# Переход в директорию сервиса
cd users-api

# Сборка образа
docker build -t users-api:latest .

# Запуск контейнера
docker run -d \
  --name users-api \
  -p 3000:3000 \
  -e DATABASE_HOST=localhost \
  -e DATABASE_PORT=5432 \
  -e DATABASE_USERNAME=postgres \
  -e DATABASE_PASSWORD=mysecretpassword \
  -e DATABASE_NAME=otus_users_db \
  users-api:latest
```

#### documents-api

```bash
# Переход в директорию сервиса
cd documents-api

# Сборка образа
docker build -t documents-api:latest .

# Запуск контейнера
docker run -d \
  --name documents-api \
  -p 3002:3002 \
  -e DATABASE_HOST=localhost \
  -e DATABASE_PORT=5432 \
  -e DATABASE_USERNAME=postgres \
  -e DATABASE_PASSWORD=mysecretpassword \
  -e DATABASE_NAME=otus_documents_db \
  documents-api:latest
```

#### dashboard-ui

```bash
# Переход в директорию сервиса
cd dashboard-ui

# Сборка образа
docker build -t dashboard-ui:latest .

# Запуск контейнера
docker run -d \
  --name dashboard-ui \
  -p 3001:80 \
  -e USERS_API_BASE_URL=http://users-api:3000 \
  -e DOCUMENTS_API_BASE_URL=http://documents-api:3002 \
  dashboard-ui:latest
```

#### Удаление отдельных контейнеров

```bash
# Остановка и удаление контейнеров
docker stop users-api documents-api dashboard-ui
docker rm users-api documents-api dashboard-ui
```


## Управление сервисами

### Остановка сервисов

```bash
# Остановка всех сервисов (данные сохраняются)
docker-compose stop

# Остановка и удаление контейнеров
docker-compose down

# Остановка с удалением томов (данные будут потеряны)
docker-compose down -v
```

### Пересборка сервисов

```bash
# Пересборка всех сервисов
docker-compose up -d --build

# Пересборка конкретного сервиса
docker-compose up -d --build users-api
```

### Логирование

```bash
# Логи всех сервисов
docker-compose logs -f

# Логи с временными метками
docker-compose logs -f -t

# Логи конкретного сервиса
docker-compose logs -f users-api
docker-compose logs -f documents-api
docker-compose logs -f dashboard-ui
```

## Структура проекта

```
DEV_OPS_HW5/
├── docker-compose.yml          # Orchestration файл
├── README.md                    # Документация
├── users-api/
│   ├── dockerfile              # Dockerfile для users-api
│   ├── package.json
│   └── src/                    # Исходный код
├── documents-api/
│   ├── dockerfile              # Dockerfile для documents-api
│   ├── package.json
│   └── src/                    # Исходный код
└── dashboard-ui/
    ├── dockerfile              # Dockerfile для dashboard-ui
    ├── nginx.conf              # Конфигурация Nginx
    ├── package.json
    └── src/                    # Исходный код
```

## Dockerfiles

### users-api
- Основа: `node:25-alpine3.22`
- Одноэтапная сборка
- Порт: 3000
- Healthcheck: каждые 30 секунд

### documents-api
- Основа: `node:25-alpine3.22`
- Одноэтапная сборка с оптимизацией для production
- Порт: 3002
- Healthcheck: каждые 30 секунд

### dashboard-ui
- Основа сборки: `node:16-alpine`
- Основа production: `nginx:alpine`
- Двухэтапная сборка (builder + production)
- Порт: 80 (проброс на 3001)
- Nginx проксирует запросы к API

## Переменные окружения

### users-api
| Переменная | Значение по умолчанию |
|------------|----------------------|
| DATABASE_HOST | postgres-users |
| DATABASE_PORT | 5432 |
| DATABASE_USERNAME | postgres |
| DATABASE_PASSWORD | mysecretpassword |
| DATABASE_NAME | otus_users_db |
| PORT | 3000 |
| HOST | 0.0.0.0 |

### documents-api
| Переменная | Значение по умолчанию |
|------------|----------------------|
| DATABASE_HOST | postgres-documents |
| DATABASE_PORT | 5432 |
| DATABASE_USERNAME | postgres |
| DATABASE_PASSWORD | mysecretpassword |
| DATABASE_NAME | otus_documents_db |
| PORT | 3002 |
| HOST | 0.0.0.0 |

### dashboard-ui
| Переменная | Значение по умолчанию |
|------------|----------------------|
| USERS_API_BASE_URL | http://users-api:3000 |
| DOCUMENTS_API_BASE_URL | http://documents-api:3002 |

## Устранение неполадок

### Контейнер не запускается

```bash
# Проверка логов
docker-compose logs <service-name>

# Проверка статуса
docker-compose ps
```

### Проблемы с базой данных

```bash
# Подключение к PostgreSQL контейнеру
docker exec -it postgres-users psql -U postgres

# Просмотр доступных баз данных
docker exec -it postgres-users psql -U postgres -l
```

### Пересоздание базы данных

```bash
# Остановка и удаление с volumes
docker-compose down -v

# Запуск заново
docker-compose up -d
```

## Сетевое взаимодействие

Все сервисы находятся в единой Docker сети `app_network`. Сервисы могут обращаться друг к другу по именам контейнеров:

- `users-api` доступен по адресу `http://users-api:3000`
- `documents-api` доступен по адресу `http://documents-api:3002`
- `dashboard-ui` доступен по адресу `http://dashboard-ui:80`

Извне сервисы доступны через проброшенные порты:
- `localhost:3000` → `users-api:3000`
- `localhost:3002` → `documents-api:3002`
- `localhost:3001` → `dashboard-ui:80`
