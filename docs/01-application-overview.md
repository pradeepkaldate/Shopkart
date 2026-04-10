# ShopKart — Application overview

## What ShopKart is

ShopKart is a **demo e-commerce web application**. Customers can browse a product catalog, search and filter by category, manage a shopping cart, and place orders. Administrators have a separate area to manage products, customers, and orders.

The UI is built with **JSP** pages; the server is **Spring Boot** with a classic **MVC** style (controllers return view names, services hold business logic).

---

## Who uses it

| Role | Purpose |
|------|---------|
| **Customer** | Sign up, log in, browse products, cart, checkout, view order history, update profile |
| **Admin** | Log in with an extra security key, view dashboard metrics, manage catalog, customers, and orders |

Customer and admin sessions are independent: the app tracks who is logged in via **server-side session** (not described as separate “roles” in Spring Security; routes enforce access in controllers).

---

## High-level request flow

```mermaid
flowchart LR
  Browser -->|HTTP| Controllers
  Controllers --> Services
  Services --> Repositories
  Repositories --> Database
  Controllers -->|Model + JSP name| Views
  Views --> Browser
  Controllers -->|file URLs| StaticUploads["uploads/ on disk"]
```

1. The **browser** sends a request (for example `GET /product`).
2. A **controller** handles the URL, calls one or more **services**, and may load the current customer or admin from the **session**.
3. **Repositories** (Spring Data JPA) read or write **entities** in the database.
4. The controller puts data on the **model** and returns a **view name** (for example `product/home` → JSP under `view/product/home.jsp`).
5. **Product and profile images** are not stored in the DB as blobs; the DB stores a **filename**, and the browser loads files from **`/uploads/...`**, which maps to files under the configured project folder (see architecture doc).

---

## Main user flows (customer)

1. **Landing / login** — `GET /` shows the login page. After `POST /login`, a successful login redirects to **`/product`** (catalog).
2. **Catalog** — **`/product`** lists products; **`/product/{id}`** shows details; **`/product/category/{name}`** and **`/product/search?prefix=...`** filter the list.
3. **Cart** — Logged-in users use **`/cartitem/cart`** to see the cart, change quantities, and remove lines. Adding to cart is typically from the product detail page (`POST` to cart endpoints under `/cartitem`).
4. **Orders** — **`/order`** lists the customer’s orders; **`/order/{id}`** shows one order. Checkout actions are **`POST`** routes under **`/order`** (for example ordering from cart).
5. **Profile** — **`/update`** (when logged in) lets the customer update details and optionally upload a profile picture.

---

## Main user flows (admin)

1. **Admin login** — **`/admin`** shows the admin login form. Login uses **email**, **password**, and **security key**; success redirects to **`/admin/dashboard`**.
2. **Dashboard** — Summary counts, sales, and quick links to management screens.
3. **Catalog** — Add/update/delete products and upload product images (under **`/admin/dashboard/...`** routes — see `AdminController`).
4. **Customers & orders** — Manage customer listings and order status from the admin UI.

---

## Demo accounts (seed data)

Populated from `src/main/resources/data.sql` on each clean schema start (with `spring.sql.init.mode=always` and deferred init as configured):

| Role | Field | Value |
|------|--------|--------|
| Customer | Email | `user@shopkart.local` |
| Customer | Password | `password` |
| Admin | Email | `admin@shopkart.local` |
| Admin | Password | `password` |
| Admin | Security key | `admin-secret-key` |

*(Passwords are stored as BCrypt hashes in the database; the plain text above is what you type in the forms.)*

---

## Where to look in the code

| Area | Package / location |
|------|-------------------|
| Web endpoints | `com.springspartans.shopkart.controller` |
| Business logic | `com.springspartans.shopkart.service` |
| Database access | `com.springspartans.shopkart.repository` |
| Entities | `com.springspartans.shopkart.model` |
| JSP views | `src/main/webapp/view/` |
| Seed data | `src/main/resources/data.sql` |

For technology stack, database profiles, and how pieces connect, see **`02-technology-and-architecture.md`**. For runnable commands, see **`03-commands-reference.md`**.
