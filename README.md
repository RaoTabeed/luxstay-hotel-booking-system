# LuxStay — Hotel Room Booking System

A full-stack hotel room booking and reservation management web application built with **Python (Flask)**, **Oracle Database (11g XE)**, **PL/SQL**, and **HTML/CSS/JavaScript**.

LuxStay lets guests browse and filter rooms across partner hotels, apply active promo codes, reserve stays with atomic booking + payment transactions, and manage reservations — while giving management real-time revenue, occupancy, payment, and staff analytics.

---

## Key Features

- **Landing Dashboard (`/`)** — Live stats (partner hotels, available rooms, registered guests, total bookings), partner hotel cards, and room categories.
- **Room Catalogue (`/rooms`)** — Filter rooms by hotel, category, and price range with input validation and quick filter reset.
- **Room Details (`/room/<id>`)** — Room specifications, hotel contact information, amenities (M:N join), and active discount codes.
- **Guest Authentication (`/register`, `/login`, `/logout`)** — Case-insensitive email + CNIC login with server-side and database-level constraint validation.
- **Reservation & Payment (`/book/<id>`)** — Live client-side price & discount calculator, overlap detection, same-day check-in support (`TRUNC(SYSDATE)`), and atomic booking + payment inserts using `RETURNING booking_id INTO`.
- **Guest Dashboard (`/dashboard`)** — Manage personal bookings, track non-cancelled spend, and cancel eligible reservations.
- **Analytics & Reports (`/admin`)** — Room status overview, revenue by hotel, payment method breakdown, popular room types, top guests by spend, and recent bookings.
- **Staff Directory (`/staff`)** — View staff members with receptionist and housekeeping specialization details.
- **REST JSON API** — `/api/rooms` and `/api/stats`.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Backend | Python 3, Flask, `python-oracledb` |
| Database | Oracle 11g XE, PL/SQL Triggers, Views, Sequences, Constraints |
| Frontend | Jinja2 Templates, Custom CSS, Vanilla JavaScript |
| Server | Gunicorn (production WSGI) |

---

## Project Structure

```text
luxstay-hotel-booking-system/
├── app.py                # Flask app, routes, DB helpers, API endpoints
├── requirements.txt      # Python dependencies
├── .env.example          # Environment variable template
├── .gitignore            # Excludes secrets, .env, Instant Client, caches
├── LICENSE               # MIT License
├── README.md
├── sql/                  # Database schema, constraints, views, PL/SQL scripts
│   ├── 01_create_tables.sql
│   ├── 02_constraints.sql
│   ├── 03_sequences.sql
│   ├── 04_indexes.sql
│   ├── 05_insert_data.sql
│   ├── 06_queries.sql
│   ├── 07_views.sql
│   ├── 08_dcl.sql
│   ├── 09_plsql.sql
│   └── 10_drop_all.sql
├── static/
│   ├── css/main.css
│   └── js/main.js
└── templates/
    ├── base.html
    ├── index.html
    ├── rooms.html
    ├── room_detail.html
    ├── book.html
    ├── dashboard.html
    ├── login.html
    ├── register.html
    ├── admin.html
    ├── staff.html
    └── error.html
```

---

## Local Setup

### 1. Prerequisites
- Python 3.10+
- Oracle 11g XE running on `localhost:1521/XE`
- Oracle Instant Client placed at `oracle_client/instantclient_21_15/` *(required for Oracle 11g thick mode; excluded from Git)*

### 2. Initialize the database
Run the scripts in `sql/` in order inside your target Oracle schema (e.g. `RMT`):

1. `01_create_tables.sql`
2. `03_sequences.sql`
3. `02_constraints.sql`
4. `04_indexes.sql`
5. `05_insert_data.sql`
6. `07_views.sql`
7. `09_plsql.sql`

### 3. Install dependencies
```bash
pip install -r requirements.txt
```

### 4. Configure environment variables
Copy `.env.example` to `.env` and fill in your credentials:

```bash
cp .env.example .env
```

| Variable | Description | Example |
|---|---|---|
| `FLASK_SECRET_KEY` | Secret key for Flask session signing | `your-random-secret` |
| `FLASK_DEBUG` | Enable debug mode locally | `true` |
| `PORT` | Server port | `5000` |
| `DB_USER` | Oracle username | `system` |
| `DB_PASSWORD` | Oracle password | `your_password` |
| `DB_DSN` | Oracle DSN | `localhost:1521/XE` |
| `DB_SCHEMA` | Target schema containing project tables | `RMT` |
| `ORACLE_CLIENT_DIR` | Optional Instant Client path | `oracle_client/instantclient_21_15` |

### 5. Run the application
```bash
python app.py
```

Open **http://127.0.0.1:5000** in your browser.

---

## API Reference

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/rooms` | Returns all currently available rooms as JSON |
| `GET` | `/api/stats` | Returns live hotel, room, guest, booking, and revenue stats |

---

## Authors

- **Sumair Akram**
- **Rao Tabeed**

## License

This project is licensed under the [MIT License](LICENSE).
