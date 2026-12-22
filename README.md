# Ticket Management System

Spring Boot 4 (Java 21) monolithic ticket management app with session-based login, JPA/MySQL persistence, a static frontend served by Spring Boot, and Swagger UI.

## Prerequisites

- Java 21 (JDK)
- Docker Desktop (for the MySQL + phpMyAdmin stack), or a local MySQL 8 instance
- Node.js 20+ only if you want to rebuild the frontend

## 1. Start the database

From the project root (`Ticket_Management`):

```powershell
docker compose up -d
```

This starts:

| Service    | URL / Port              | Credentials                      |
|------------|-------------------------|----------------------------------|
| MySQL      | `localhost:3306`        | database `ticket_db`, user `ticket_user` / `0000`, root / `root` |
| phpMyAdmin | http://localhost:8090   | user `ticket_user` / `0000` or root / `root` |

On the first start (empty `mysql_data` volume), MySQL automatically runs the SQL files mounted into `/docker-entrypoint-initdb.d`:

- `scripts/01_schema.sql` - creates `ticket_db`, the `ticket_user` account, and the `user` and `tickets` tables
- `scripts/02_seed_data.sql` - inserts demo users and sample tickets

### Initialize the database manually

If the volume already existed before these scripts were added, or you use a different MySQL container, run the scripts with the helper script:

```powershell
.\scripts\init-db.ps1
```

Default target is the compose container `mysql-phpmyadmin-mysql` with root password `root`. To target another container/password:

```powershell
.\scripts\init-db.ps1 -Container mysql-phpmyadmin-mysql -RootPassword root
```

Or execute the SQL files directly:

```powershell
Get-Content .\scripts\01_schema.sql -Raw | docker exec -i mysql-phpmyadmin-mysql mysql -uroot -proot --default-character-set=utf8mb4
Get-Content .\scripts\02_seed_data.sql -Raw | docker exec -i mysql-phpmyadmin-mysql mysql -uroot -proot --default-character-set=utf8mb4
```

You can also import both files through phpMyAdmin. Both scripts are idempotent, so they are safe to run repeatedly.

> If you already have another compose project named `mysql-phpmyadmin` running from a different folder, stop it first or change the `name:` at the top of `compose.yaml` so the two stacks do not conflict over container names and port `3306`.

> If another MySQL/MariaDB instance is already using port `3306` on your machine, either stop it or change the host port in `compose.yaml` and the datasource URL in `src/main/resources/application.yaml` to match.

## 2. Run the application

Windows (PowerShell / CMD):

```powershell
.\mvnw.cmd spring-boot:run
```

macOS / Linux:

```bash
./mvnw spring-boot:run
```

The app starts on http://localhost:8080.

- Web UI: http://localhost:8080 (redirects to `/login.html`)
- Swagger UI: http://localhost:8080/swagger-ui.html
- OpenAPI JSON: http://localhost:8080/v3/api-docs

### Demo accounts

The app seeds these users on startup (`SampleUserSeeder`) and the seed SQL creates them with the same passwords:

| Username | Password  |
|----------|-----------|
| `admin`  | `admin123`|
| `john`   | `john1234`|

New users can also register via `POST /api/auth/register`.

## Configuration

Main settings live in `src/main/resources/application.yaml`:

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/ticket_db
    username: ticket_user
    password: "0000"
  jpa:
    hibernate:
      ddl-auto: update
```

`ddl-auto: update` keeps existing tables and data across restarts, so the SQL schema and dummy data persist. Tables can also be created automatically by Hibernate, but the scripts in `scripts/` provide a reproducible schema + seed.

## Database scripts

| File | Purpose |
|------|---------|
| `scripts/01_schema.sql` | Creates `ticket_db`, `ticket_user`, and tables `user` / `tickets` |
| `scripts/02_seed_data.sql` | Inserts demo users and sample tickets (idempotent `INSERT IGNORE`) |
| `scripts/init-db.ps1` | Runs both SQL files against a Docker MySQL container |

Table summary:

- `user`: `id`, `username` (unique, max 50), `password_hash` (BCrypt)
- `tickets`: `id`, `title`, `description`, `ticket_status` (`OPEN`, `IN_PROGRESS`, `CLOSED`), `priority` (`LOW`, `MEDIUM`, `HIGH`), `status` (`1` = active, `0` = soft-deleted)

## API overview

| Method | Path | Notes |
|--------|------|-------|
| POST | `/api/auth/register` | Public registration |
| GET | `/api/auth/me` | Current logged-in user |
| GET | `/api/tickets` | List active tickets |
| GET | `/api/tickets/{id}` | Get a ticket |
| POST | `/api/tickets` | Create a ticket |
| PUT | `/api/tickets/{id}` | Update a ticket |
| DELETE | `/api/tickets/{id}` | Soft-delete a ticket |

Authentication uses form login (`POST /login` with `username` and `password`) and session cookies. API calls without a session return `401`.

## Rebuild the frontend (optional)

Pre-built frontend assets are already committed under `src/main/resources/static`, so the steps above are enough to run the app. If you change the frontend source in `../frontend`:

```powershell
cd ..\frontend
npm install
npm run build
cd ..\Ticket_Management
.\mvnw.cmd spring-boot:run
```

Vite writes production files to `src/main/resources/static`. During frontend development you can run `npm run dev` in `frontend`; Vite proxies `/api` to Spring Boot at http://localhost:8080.

## Troubleshooting

### `Unable to determine Dialect without JDBC metadata`

Hibernate could not connect to MySQL or could not read the database metadata. Common causes:

1. MySQL is not running: check `docker ps` and `docker compose up -d`.
2. The database `ticket_db` or user `ticket_user` does not exist. Run `.\scripts\init-db.ps1` (or the two SQL files).
3. Port/host mismatch: `application.yaml` uses `localhost:3306`; make sure MySQL is listening there.

### `Access denied for user 'ticket_user'`

Run the schema script (or reset the account inside the container):

```powershell
docker exec -it mysql-phpmyadmin-mysql mysql -u root -p
```

```sql
ALTER USER 'ticket_user'@'%' IDENTIFIED BY '0000';
GRANT ALL PRIVILEGES ON ticket_db.* TO 'ticket_user'@'%';
FLUSH PRIVILEGES;
EXIT;
```

Verify the connection:

```powershell
docker exec -it mysql-phpmyadmin-mysql mysql -u ticket_user -p ticket_db
```

Password: `0000`.

### Tables are empty after every restart

Older versions of `application.yaml` used `ddl-auto: create-drop`, which drops tables on shutdown. It is now set to `update`; re-run `.\scripts\02_seed_data.sql` if you need to restore the demo tickets after previously running with `create-drop`.
