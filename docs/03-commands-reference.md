# ShopKart — Commands reference

Run these from the **project root** (`Sanket Project` / repo root) unless noted. On Windows **PowerShell** or **Command Prompt**, use the same commands where applicable.

---

## Prerequisites

- **Java 17** and **Maven** on the PATH (for local JVM builds and runs).
- **Docker Desktop** (or Docker Engine + Compose plugin) for containerized run.

---

## Maven — build and test

| Command | Description |
|---------|-------------|
| `mvn clean` | Deletes the `target/` directory (compiled classes and packaged artifacts). |
| `mvn compile` | Compiles main sources without running tests or packaging. |
| `mvn test` | Runs unit/integration tests (`src/test`). |
| `mvn package` | Compiles, runs tests, and produces **`target/shopkart-0.0.1-SNAPSHOT.war`**. |
| `mvn -DskipTests package` | Same as `package` but **skips tests** (faster; used in the `Dockerfile`). |
| `mvn clean package` | Clean build: remove `target/`, then full package with tests. |
| `mvn spring-boot:run` | Starts the app with Maven’s Spring Boot plugin (uses **`application.properties`**, H2 by default). |

---

## Local run — Java (no Docker)

| Command | Description |
|---------|-------------|
| `java -jar target/shopkart-0.0.1-SNAPSHOT.war` | Runs the packaged WAR with **embedded Tomcat** after `mvn package`. Uses **H2** and port **8099** unless you override properties. |
| `java -jar target/shopkart-0.0.1-SNAPSHOT.war --spring.profiles.active=docker` | **Not** useful alone: profile `docker` expects MySQL at host **`mysql`**, which only exists on the Docker network. Use Compose for MySQL, or stay on default profile locally. |

**Tip:** Run the JAR from the **project root** (or set `PROJECT_PATH`) so **`uploads/`** resolves correctly for images.

---

## Docker Compose — build and lifecycle

| Command | Description |
|---------|-------------|
| `docker compose up --build` | Builds the **app** image if needed, starts **MySQL** and **app**, attaches logs to the terminal. Ctrl+C stops containers. |
| `docker compose up --build -d` | Same as above but **detached** (background); containers keep running after the command returns. |
| `docker compose up` | Starts existing containers using current images (no rebuild unless images are missing). |
| `docker compose down` | Stops and removes containers created by Compose for this project; **default network** removed. **Named volumes are kept** (MySQL data persists). |
| `docker compose down -v` | Like `down`, but also **removes named volumes** (fresh MySQL data on next `up`). |
| `docker compose ps` | Lists services, state, and port mappings (for example `8099:8099` on **app**). |
| `docker compose logs` | Streams logs from all services (follow with `-f`). |
| `docker compose logs app` | Logs from the **shopkart-app** container only. |
| `docker compose logs mysql` | Logs from the **MySQL** container only. |
| `docker compose logs --tail=100 app` | Last **100** lines of app logs (no follow). |
| `docker compose build` | Builds (or rebuilds) images without starting containers. |
| `docker compose build --no-cache app` | Full rebuild of the **app** image ignoring layer cache. |

---

## Docker — single-container inspection (optional)

| Command | Description |
|---------|-------------|
| `docker ps` | Running containers (names, IDs, ports). |
| `docker ps -a` | All containers including stopped. |
| `docker logs shopkart-app` | Full logs of the app container (use container name from `docker compose ps`). |
| `docker logs -f shopkart-app` | Follow app logs in real time. |
| `docker exec -it shopkart-app sh` | Open a shell **inside** the app container (debugging; image has `sh`). |

---

## Git — sharing seed product images

Product images live under **`uploads/product/`**. **`uploads/customer/`** is gitignored (user uploads).

| Command | Description |
|---------|-------------|
| `git add uploads/product/` | Stage seed product images so clones include them. |
| `git status` | See tracked/untracked files before commit. |
| `git commit -m "Add seed product images"` | Record staged files in history. |
| `git push` | Upload commits so others get images after `git clone`. |

Without committing **`uploads/product/`**, other machines must **copy the same image files** manually for filenames in `data.sql` to resolve.

---

## URLs after startup

| URL | When |
|-----|------|
| http://localhost:8099/product | Main product catalog (local or Docker). |
| http://localhost:8099/ | Customer login page. |
| http://localhost:8099/h2-console | **H2 console** (local profile only; JDBC URL `jdbc:h2:mem:shopkart`, user `sa`). |
| http://localhost:8099/admin | Admin login. |

---

## Related documentation

- **What the app does:** `01-application-overview.md`
- **Stack and database design:** `02-technology-and-architecture.md`
