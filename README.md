# LuxStay — Hotel Room Booking System

A full-stack Hotel Room Booking System built with **Python (Flask)**, **Oracle 11g XE**, **HTML/CSS/JavaScript**, and **PL/SQL** as a **CL2005 – Database Systems Lab** semester project at **FAST NUCES Chiniot-Faisalabad Campus**.

---

## Features

- **Home Page (`/`)** — Live statistics (partner hotels, available rooms, registered guests, total bookings), partner hotel cards, and room categories.
- **Room Catalogue (`/rooms`)** — Filter rooms by hotel, room type, and price range with safe validation and clear-filter support.
- **Room Details (`/room/<id>`)** — View room specs, hotel contact info, amenities (M:N join), and active discount codes.
- **Guest Auth (`/register`, `/login`, `/logout`)** — Register and sign in using email and CNIC with validation matching Oracle `CHECK` and `UNIQUE` constraints.
- **Room Booking (`/book/<id>`)** — Live price & discount calculator, overlap detection, same-day check-in support (`TRUNC(SYSDATE)`), and atomic booking + payment insertion via `RETURNING booking_id INTO`.
- **Guest Dashboard (`/dashboard`)** — View personal bookings, total non-cancelled spend, and cancel `CONFIRMED` or `PENDING` reservations.
- **Management Reports (`/admin`)** — Room status overview, revenue by hotel, payment breakdown, popular room types (`HAVING COUNT > 3`), top guests by spend, and recent bookings.
- **Staff Directory (`/staff`)** — View staff members along with receptionist and housekeeping specialization details.
- **JSON API Endpoints** — `/api/rooms` and `/api/stats`.

---

## Tech Stack

- **Backend:** Python 3, Flask, `python-oracledb` (thick mode for Oracle 11g XE)
- **Database:** Oracle 11g XE (`RMT` schema) — tables, constraints, sequences, indexes, views, DCL, PL/SQL triggers
- **Frontend:** Jinja2 HTML templates, custom dark/gold CSS, vanilla JavaScript

---

## Project Structure

```text
db project website/
├── app.py                   # Flask application, routes, DB helpers, API endpoints
├── requirements.txt         # Python dependencies
├── .env.example             # Environment variable template (copy to .env)
├── .gitignore               # Ignores secrets, .env, oracle_client/, caches
├── templates/               # Jinja2 HTML templates
│   ├── base.html
│   ├── index.html
│   ├── rooms.html
│   ├── room_detail.html
│   ├── book.html
│   ├── dashboard.html
│   ├── login.html
│   ├── register.html
│   ├── admin.html
│   ├── staff.html
│   └── error.html
├── static/
│   ├── css/main.css
│   └── js/main.js
└── extracted_project/       # SQL scripts & project requirements document
    └── 24F-0768_24F-0503_HotelRoomBookingSystem/sql/
        ├── 01_create_tables.sql
        ├── 02_constraints.sql
        ├── 03_sequences.sql
        ├── 04_indexes.sql
        ├── 05_insert_data.sql
        ├── 06_queries.sql
        ├── 07_views.sql
        ├── 08_dcl.sql
        ├── 09_plsql.sql
        └── 10_drop_all.sql
```

---

## Local Setup

### 1. Prerequisites
- Python 3.10+
- Oracle 11g XE running locally on `localhost:1521/XE`
- Oracle Instant Client (e.g. `instantclient_21_15`) placed at `oracle_client/instantclient_21_15/` (excluded from Git because of size/OS specificity)

### 2. Set up the database
Run the SQL scripts in order inside your Oracle schema (`RMT`):
1. `01_create_tables.sql`
2. `03_sequences.sql`
3. `02_constraints.sql`
4. `04_indexes.sql`
5. `05_insert_data.sql`
6. `07_views.sql`
7. `09_plsql.sql`

### 3. Install Python dependencies
```bash
pip install -r requirements.txt
```

### 4. Configure environment variables
Copy `.env.example` to `.env` and fill in your local Oracle credentials:

```bash
cp .env.example .env
```

```env
FLASK_SECRET_KEY=your-random-secret-key
FLASK_DEBUG=true
PORT=5000

DB_USER=system
DB_PASSWORD=your_oracle_password
DB_DSN=localhost:1521/XE
DB_SCHEMA=RMT
```

### 5. Run the app
```bash
python app.py
```

Open **http://127.0.0.1:5000** in your browser.

---

## Team

- **Sumair Akram** · `24F-0768`
- **Rao Tabeed** · `24F-0503`
- **Course:** CL2005 – Database Systems Lab (Spring 2026)
- **Campus:** FAST NUCES Chiniot-Faisalabad
