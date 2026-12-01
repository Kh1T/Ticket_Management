# Swagger

## Start MySQL

```bash
docker compose up -d
```

## Start the application

```bash
./mvnw spring-boot:run
```

## Build and serve the frontend

Build the frontend before starting Spring Boot. Vite writes the production files
to `src/main/resources/static`, where Spring Boot serves them from the same
origin as the API.

```bash
cd ../frontend
npm install
npm run build
cd ../backend
./mvnw spring-boot:run
```

Open `http://localhost:8080`. During frontend development, start Spring Boot
and run `npm run dev` from `frontend`; Vite proxies `/api` requests to Spring
Boot at `http://localhost:8080`.

## Open Swagger UI

Visit:

```text
http://localhost:8080/swagger-ui.html
```

The OpenAPI JSON is available at:

```text
http://localhost:8080/v3/api-docs
```
MySQL User Configuration

If you encounter Access denied for user 'ticket_user' when connecting to MySQL or phpMyAdmin, follow these steps.

1. Login to MySQL as Root
```text
docker exec -it ticket_system mysql -u root -p
```
Enter the root password defined in compose.yaml.

2. Reset MySQL User Password
```text
ALTER USER 'ticket_user'@'%'
IDENTIFIED BY '0000';
```
3. Grant Database Permissions
```text
GRANT ALL PRIVILEGES ON ticket_db.*
TO 'ticket_user'@'%';
```
4. Exit MySQL
```text
EXIT;
```
5. Verify MySQL Connection
```text
docker exec -it ticket_system mysql -u ticket_user -p ticket_db
```
Enter password: 0000
