# NexusPlay Gaming Lounge — Full-Stack App

Full-stack gaming center management application for **2× PS5** and **4× PS4** stations, built with **Next.js** (frontend), **Node.js + Express + Prisma** (backend), and **MySQL** (database), with a single importable `.sql` database file.

## Project Structure

- `database/nexusplay_db.sql` — **Single MySQL 8.0 import file** (creates `nexusplay_db`, all tables matching Prisma, and demo seed data).
- `backend/` — Node.js + Express + Prisma + MySQL REST API, JWT auth, Server-Sent Events (`/api/events`), and background 5-minute warning/expiry monitor.
- `frontend/` — Next.js App Router + Tailwind CSS with 3 portals:
  - `/customer` — Customer login/signup, personal QR pass, live countdown, 5-minute alarm, and session history.
  - `/attendant` — Attendant login, webcam/manual/quick QR scanner, check-in time marking, system & duration selector, live 6-console grid, and 5-minute alarm.
  - `/admin` — Owner-only Admin Panel for PS5/PS4 hourly pricing, 5-minute alert config, console maintenance, customer directory, audit log, and CSV export.

## 1. Import the Single MySQL Database File

### Option A: MySQL CLI
```bash
mysql -u root -p < database/nexusplay_db.sql
```

### Option B: MySQL Workbench / phpMyAdmin
1. Open MySQL Workbench (**Server → Data Import → Import from Self-Contained File**) or phpMyAdmin (**Import**).
2. Select `database/nexusplay_db.sql` and run the import.

## 2. Configure Database Credentials

Update `backend/.env` with your MySQL username and password:
```env
DATABASE_URL="mysql://root:YOUR_PASSWORD@localhost:3306/nexusplay_db"
PORT=4000
FRONTEND_URL="http://localhost:3000"
JWT_SECRET="nexusplay-super-secret-jwt-key-change-me-2026"
```

## 3. Run Backend & Frontend

Open two terminals (or run `npm run dev` from root if `concurrently` is installed):

**Terminal 1 — Backend (http://localhost:4000):**
```bash
cd backend
npm install
npx prisma generate
npm run dev
```

**Terminal 2 — Frontend (http://localhost:3000):**
```bash
cd frontend
npm install
npm run dev
```

## Demo Accounts (Pre-seeded in `nexusplay_db.sql`)

| Role | Login Identifier | Password | Portal |
| :--- | :--- | :--- | :--- |
| **Admin (Owner)** | `admin` | `admin123` | `/admin` |
| **Attendant** | `attendant` | `attendant123` | `/attendant` |
| **Customer (Aarav)** | `9876543210` or `CUST-1001` | `player123` | `/customer` |
| **Customer (Diya)** | `9840123456` or `CUST-1002` | `player123` | `/customer` |
| **Customer (Vikram)** | `9940055667` or `CUST-1003` | `player123` | `/customer` |
| **Customer (Karthik)** | `9790988776` or `CUST-1004` | `player123` | `/customer` |
