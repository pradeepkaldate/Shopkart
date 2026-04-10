# ShopKart — Technology stack and architecture

## Technology stack

| Layer | Technology |
|-------|------------|
| Language | Java 17 |
| Framework | Spring Boot 3.3.x |
| Web | Spring Web (MVC), embedded **Tomcat** |
| Views | **JSP** + JSTL (under `src/main/webapp`) |
| Persistence | **Spring Data JPA**, **Hibernate** |
| Security | Spring Security (configured to **permit all** URLs in this demo; session still used for login state in services) |
| Build / package | **Maven**, **WAR** packaging (executable with `java -jar`) |
| Local database | **H2** (in-memory) |
| Docker database | **MySQL 8** (via Docker Compose) |
| Container runtime | **Docker**, **Docker Compose** |

Other libraries include **Lombok** (entity boilerplate) and **Tomcat Jasper** (JSP compilation).

---

## How the database fits in

### Two runtime profiles

| Mode | How you run | Active config | Database |
|------|-------------|---------------|----------|
| **Local / IDE** | Default Spring Boot start, no `docker` profile | `application.properties` | **H2** in-memory (`jdbc:h2:mem:shopkart`) |
| **Docker** | `docker compose up` sets `SPRING_PROFILES_ACTIVE=docker` | `application-docker.properties` | **MySQL** at host `mysql`, database `shopkart` |

Both modes use the same JPA **entities** and the same **`data.sql`** seed file (see below).

### Schema creation and seed data

1. **`spring.jpa.hibernate.ddl-auto=create-drop`** — Hibernate creates tables when the app starts (and drops them on shutdown in this configuration).
2. **`spring.jpa.defer-datasource-initialization=true`** — Schema is created **before** SQL scripts run.
3. **`spring.sql.init.mode=always`** — `data.sql` on the classpath runs after the schema exists, inserting demo users, admin, and products.

So: **Hibernate owns the table structure**; **`data.sql` only inserts rows** that match those tables.

### Main entities and relationships (conceptual)

- **`Customer`** — Registered shopper; can have many **`CartItem`** and **`Order`** rows.
- **`Product`** — Catalog item (name, category, brand, price, **image filename**, stock, discount).
- **`CartItem`** — Line in a cart: links **customer** + **product** + quantity.
- **`Order`** — Placed order: links **customer** + **product**, status, totals, timestamps (table name **`Orders`** in the database).
- **`Admin`** — Stored in table **`shop_admin`** (username, password hash, email, security key).

Repositories are Spring Data interfaces (`JpaRepository`, etc.) in `com.springspartans.shopkart.repository`. Services coordinate transactions and rules; controllers stay thin.

---

## How file uploads work with the database

- **`file.project-path`** (optional override **`PROJECT_PATH`**) + **`file.image-path=uploads`** define the root directory for uploads on disk.
- **`ImageStorageConfig`** exposes a bean with the absolute upload root; **`WebConfig`** maps **`/uploads/**`** to that folder so browsers can load **`/uploads/product/<filename>`** and **`/uploads/customer/<filename>`**.
- The **database stores only the file name** (for products) or customer profile picture name—not the binary image.

**Docker:** the image copies the repo’s **`uploads/`** tree into **`/app`** and sets **`PROJECT_PATH=/app`**, so seed products in `data.sql` match files under **`uploads/product/`**.

**Local:** defaults to **`./uploads`** relative to the process working directory (usually the project root), so the same paths work if you keep **`uploads/product/`** next to the WAR or run from the project root.

---

## Docker architecture (Compose)

```mermaid
flowchart TB
  subgraph host["Your machine"]
    Browser --> Port8099["localhost:8099"]
  end
  Port8099 --> App["shopkart-app container\nSpring Boot WAR"]
  App --> MySQL["shopkart-mysql container\nMySQL 8"]
  App --> VolApp["/app/uploads\n(copied at image build)"]
  MySQL --> VolDB["Named volume\nshopkart-mysql-data"]
```

- **`mysql` service** — Creates database **`shopkart`**, user **`shopkart`**, password from Compose file; data persists in a **Docker volume** until removed.
- **`app` service** — Builds from the **`Dockerfile`** (Maven builds WAR, runtime copies **`uploads/`**), waits until MySQL is **healthy**, then starts with profile **`docker`**.
- MySQL is **not** published to the host by default (avoids clashing with a local MySQL on port 3306); only the app container needs to reach it on the Compose network.

---

## Configuration files (quick reference)

| File | Role |
|------|------|
| `src/main/resources/application.properties` | Default app: H2, port 8099, JSP prefix, uploads, JPA + `data.sql` |
| `src/main/resources/application-docker.properties` | MySQL URL, credentials, same JSP/upload keys for container paths |
| `src/main/resources/data.sql` | Seed customers, admin, products |
| `docker-compose.yml` | MySQL + app services, env, healthcheck, volume |
| `Dockerfile` | Multi-stage build: Maven → JRE image + WAR + `uploads/` |

---

## Related documentation

- **User-facing flows and features:** `01-application-overview.md`
- **Commands to build, run, and operate:** `03-commands-reference.md`
