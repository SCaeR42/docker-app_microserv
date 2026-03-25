# Создание сетей
# docker network create users_api_network || true
# docker network create documents_api_network || true
docker network create app_network || true

# Для чистого перезапуска
docker rm -f $(docker ps -aq)
docker rm users-api
docker rmi users-api


# # Запуск контейнеров с DB
docker run --name postgres-users \
  --network app_network \
  -p 5432:5432 \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=mysecretpassword \
  -e POSTGRES_DB=otus_users_db \
  -v postgres-users-data:/var/lib/postgresql/data \
  -dt postgres:16


# # docker build -t exarch42/users-api:v1.1 ./users-api/
# # docker run --name users-api -p 3000:3000 -dt --network app_network exarch42/users-api:v1.1
docker run -dt\
  --name users-api \
  --network app_network \
  -p 3000:3000 \
  --env-file users-api.env \
  exarch42/users-api:v1.1



docker rm documents-api -f
docker rmi documents-api -f
docker rm pg_documents_api -f

# Запуск контейнеров с DB
docker run --name postgres-documents \
  --network app_network \
  -p 5433:5432 \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=mysecretpassword \
  -e POSTGRES_DB=otus_documents_db \
  -v postgres-documents-data:/var/lib/postgresql/data \
  -dt postgres:16


# docker build -t exarch42/documents-api:v1.0 ./documents-api/
# docker run --name documents-api -p 3002:3002 -dt --network app_network exarch42/documents-api:v1.0

docker run -dt \
  --name documents-api \
  --network app_network \
  -p 3002:3002 \
  --env-file documents-api.env \
  exarch42/documents-api:v1.0


docker rmi dashboard-ui -f
docker rm dashboard-ui -f

# docker build -t exarch42/dashboard-ui:v1.0 ./dashboard-ui/
docker run  -dt \
  --name dashboard-ui \
  -p 3001:80 \
  --network app_network \
  --env-file dashboard-ui.env \
  exarch42/dashboard-ui:v1.0

