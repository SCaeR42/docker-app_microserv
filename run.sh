# Создание сетей
# docker network create users_api_network || true
# docker network create documents_api_network || true
docker network create app_network || true

# Для чистого перезапуска
docker rm -f $(docker ps -aq)
docker rm users-api
docker rmi users-api


Запуск контейнеров с DB
docker run --name pg_users_api \
  --network app_network \
  -p 5432:5432 \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=mysecretpassword \
  -e POSTGRES_DB=otus_users_db \
  -v postgres-users-data:/var/lib/postgresql/data \
  -dt postgres:16


docker build -t users-api ./users-api/

docker run --name users-api -p 3000:3000 -dt --network app_network users-api



docker rm documents-api -f
docker rmi documents-api -f
docker rm pg_documents-api -f

# Запуск контейнеров с DB
docker run --name pg_documents_api \
  --network app_network \
  -p 5433:5432 \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=mysecretpassword \
  -e POSTGRES_DB=otus_documents_db \
  -v postgres-documents-data123:/var/lib/postgresql/data \
  -dt postgres:16


docker build -t documents-api ./documents-api/

docker run --name documents-api -p 3002:3002 -dt --network app_network documents-api


docker rmi dashboard-ui -f
docker rm dashboard-ui -f

docker build -t dashboard-ui ./dashboard-ui/
docker run --name dashboard-ui -p 3001:80 -dt --network app_network dashboard-ui

