# Ticket Booking System (Full Version)

A complete ticket booking system built during a 3-month internship
(University of Computer Studies, Meiktila). It has **three parts** that work together:

| Part | Folder | Technology | Who uses it |
|------|--------|------------|-------------|
| **Backend (API + database)** | `ticket_laravel/` | PHP, Laravel, MySQL | The mobile app and the admin panel both talk to it |
| **Frontend (Admin web panel)** | inside `ticket_laravel/` (Blade views) | HTML, CSS, JavaScript, Bootstrap, Tailwind | Admin / staff |
| **Mobile app** | `ticket_flutter/` | Flutter, Dart | Passengers (Android & iOS) |
| **Documentation** | `Book/` | Word, PDF, PowerPoint | Report and presentation |

> **Note on naming:** the report and slides call it the *Airline Ticket System*
> (flights, airlines). The Flutter app is titled *Bus Ticket Booking* and uses
> bus/seat wording in some screens. It is the same system — the API fields are
> named `flight_type`, `flight_service`, etc.

---

## 1. Repository layout

```
ticket_system_full_version/
├── README.md                      ← this file
├── Book/
│   ├── Airline Ticket System.pptx                  ← PowerPoint presentation (47 slides)
│   ├── Mg Bhone Myat Hein (5CS-45) Book.docx       ← Full internship report (Word)
│   ├── Mg Bhone Myat Hein (5CS-45) Book.pdf        ← Same report as PDF
│   ├── Mg Bhone Myat Hein (5CS-45) cover_page.docx ← Cover page (Word)
│   └── Mg Bhone Myat Hein (5CS-45) cover_page.pdf  ← Cover page (PDF)
├── Mg Bhone Myat Hein (5CS-45) Book.pdf            ← Copy of the report
├── ticket_laravel/                ← Backend API + Admin panel (Laravel) – git submodule
└── ticket_flutter/                ← Mobile app (Flutter)
    ├── lib/
    │   ├── main.dart              ← App entry point
    │   ├── user_manager.dart      ← Keeps logged-in user + token (SharedPreferences)
    │   ├── api/
    │   │   ├── api_constant.dart  ← *** Backend URL is set here ***
    │   │   └── services/          ← auth, bus/trip, booking, my-booking, data services
    │   ├── models/                ← Trip, Ticket, User, Passenger models
    │   ├── screens/               ← All app screens (see section 5)
    │   ├── widgets/               ← Reusable UI pieces
    │   └── constants/colors/      ← App colours
    ├── images/                    ← App images / launcher icon
    └── pubspec.yaml               ← Flutter dependencies
```

---

## 2. What is Backend, Frontend and Mobile?

### Backend — `ticket_laravel/` (PHP / Laravel / MySQL)
The backend is the **server**. It:
- Stores everything in a **MySQL** database (users, airlines, cities, routes,
  flights/buses, trips, seats, bookings, payments).
- Exposes a **REST API** (JSON over HTTP) that the mobile app calls.
- Handles login/register with token authentication (Laravel Sanctum, `Bearer` token).
- Serves the **admin panel** web pages.

Main database entities (from the ER diagram in the book):
`Users`, `Admins`, `Regions/States`, `Cities`, `Routes`, `Airlines`,
`Flights`, `Trips` (`Way_Schedule`), `Seats`, `Bookings/Tickets`, `Payments`.

### Frontend — Admin web panel (HTML / CSS / JS / Bootstrap / Tailwind)
The frontend is the **website the admin opens in a browser**. It is built with
Laravel Blade views + Breeze authentication. From the dashboard the admin can:
- See totals: airlines, flights, cities, routes, users, tickets, payments (with charts).
- **Add / Edit / Delete**: Regions & States, Airlines, Cities, Flights, Routes, Trips.
- Manage **Users**, view **Tickets** (by date, with status) and **Payment records**
  (summary per payment method: KBZ Pay, Wave Pay, AYA Pay, CB Pay …).

### Mobile — `ticket_flutter/` (Flutter / Dart)
The mobile app is what the **passenger** installs on Android / iOS. It talks
to the backend API only (it never touches the database directly).

---

## 3. How the system works (end-to-end flow)

```
 Passenger (Flutter app)                Backend (Laravel API)               Admin (Web panel)
 ───────────────────────                ──────────────────────              ─────────────────
 1. Register / Login  ───────────────►  POST /api/register, /api/login
                      ◄───────────────  returns user + Bearer token
 2. Pick From / To city ─────────────►  GET  /api/cities
 3. Pick date, search  ──────────────►  GET  /api/ways   (trips + booked seats)
 4. Choose trip → see seat map
    (booked seats shown as taken)
 5. Select seats → enter passenger info
 6. Review trip → choose payment
    (KBZ Pay / Wave Pay / AYA Pay / CB Pay …)
 7. Confirm booking ─────────────────►  POST /api/bookings  (201 Created)   ──► Admin sees ticket
                                                                                & payment record,
 8. "My Bookings" ───────────────────►  GET  /api/users/{id}                    can confirm status
    View details, download ticket PDF
 9. Profile / Edit ──────────────────►  GET /api/profile, POST /api/update-profile
10. Logout ──────────────────────────►  POST /api/logout
```

**Admin flow:** Admin login → Dashboard → manage master data (regions, cities,
airlines, routes, flights) → create **Trips** for a date with price & class →
passengers book those trips → admin monitors **Tickets** and **Payments** → logout.

### API endpoints used by the mobile app

| Method | Endpoint | Auth | Purpose |
|--------|----------|------|---------|
| POST | `/api/register` | – | Create account (name, email, password) |
| POST | `/api/login` | – | Login, returns token |
| POST | `/api/logout` | Bearer | Logout |
| GET | `/api/profile` | Bearer | Current user |
| POST | `/api/update-profile` | Bearer | Update name / email / password / photo |
| GET | `/api/cities` | – | List of cities for From/To pickers |
| GET | `/api/ways` | – | Available trips (route, times, fare, class, services, booked seats) |
| POST | `/api/bookings` | Bearer | Create booking (`user_id, trip_id, seats[], departure_date, total_price, payment_method, phone_number`) |
| GET | `/api/users/{id}` | – | User's bookings ("My Bookings") |

---

## 4. How to run

### 4.1 Prerequisites

| Tool | Used for |
|------|----------|
| XAMPP (Apache + MySQL) or standalone MySQL | Database |
| PHP ≥ 8.1 + Composer | Laravel backend |
| Node.js + npm | Compiling admin panel CSS/JS (Vite) |
| Flutter SDK ≥ 3.6 (Dart ≥ 3.6) | Mobile app |
| Android Studio (emulator) or a real phone | Running the app |
| VS Code | Editing |
| Postman | Testing the API |

### 4.2 Get the backend code

`ticket_laravel/` is a **git submodule** and is empty right after a plain clone.
Either pull it in:

```bash
git submodule update --init --recursive
```

or copy the Laravel project files into `ticket_laravel/` manually.

### 4.3 Run the backend + admin panel (Laravel)

```bash
cd ticket_laravel

# 1. install PHP and JS dependencies
composer install
npm install

# 2. environment
copy .env.example .env          # (Linux/mac: cp .env.example .env)
php artisan key:generate

# 3. edit .env – database settings
#    DB_CONNECTION=mysql
#    DB_HOST=127.0.0.1
#    DB_PORT=3306
#    DB_DATABASE=ticket_system      ← create this database in phpMyAdmin first
#    DB_USERNAME=root
#    DB_PASSWORD=

# 4. create tables (+ sample data if seeders exist)
php artisan migrate --seed
php artisan storage:link           # so uploaded logos/images are reachable

# 5. build admin panel assets and start the server
npm run build                      # or: npm run dev  (keeps watching)
php artisan serve --host=0.0.0.0 --port=8000
```

- Admin panel: open **http://localhost:8000** (login with the admin account
  created by the seeder, or register one).
- API base: **http://localhost:8000/api**
- `--host=0.0.0.0` is important so a phone on the same Wi-Fi can reach the API.

### 4.4 Run the mobile app (Flutter)

**Step 1 – point the app at your backend.**
Open [ticket_flutter/lib/api/api_constant.dart](ticket_flutter/lib/api/api_constant.dart):

```dart
const String baseUrl      = 'http://192.168.107.17:8000/api';
const String baseimageUrl = 'http://192.168.107.17:8000';
```

Change the IP depending on where you run the app:

| Where the app runs | Value to use |
|--------------------|--------------|
| Android emulator | `http://10.0.2.2:8000` |
| iOS simulator | `http://127.0.0.1:8000` |
| Real phone (same Wi-Fi) | `http://<your-PC-LAN-IP>:8000` — find it with `ipconfig` (Windows) / `ifconfig` (mac/Linux) |

**Step 2 – install and run.**

```bash
cd ticket_flutter
flutter pub get
flutter devices              # check the emulator / phone is listed
flutter run                  # debug run on the selected device
```

**Build a release APK** (to install on any Android phone):

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

Generate the launcher icon (after changing `images/R.png`):

```bash
dart run flutter_launcher_icons
```

### 4.5 Quick check that everything is connected

1. Backend running → open `http://localhost:8000/api/cities` in a browser, you should see JSON.
2. Log in to the admin panel and create at least: a Region, two Cities, an Airline,
   a Route, a Flight, and a Trip for today's date.
3. Launch the app → register → choose the two cities → search → the trip appears.

---

## 5. How it looks (screens)

### Mobile app (`ticket_flutter/lib/screens/`)

| Screen | File | What you see |
|--------|------|--------------|
| Splash / Auth check | `splash_screen.dart`, `auth_check_screen.dart` | Logo, then goes to Login or Home depending on saved token |
| Login / Register | `login/login_screen.dart`, `login/register_screen.dart` | Email + password forms |
| Main (bottom nav) | `main_screen.dart`, `widgets/Bottom_Navigation.dart` | Tabs: Home · Bookings · Profile |
| Home | `home/home_screen.dart` | From / To city, date, passenger count, **Search** button |
| City selection | `home/city_Selection_Screen.dart` | Searchable list of cities |
| Available trips | `bus/bus_screen.dart` | Trip cards: operator logo, times, class, price, seats left |
| Seat selection | `seat/seat_selection_screen.dart`, `seat/seat_screen.dart` | Visual seat map with legend (available / selected / booked), live total price |
| Passenger info | `user_information/user_information_screen.dart` | Name, phone, email, gender, passenger type, notes |
| Review trip | `review_trip/review_trip_screen.dart` | Full summary before paying |
| Payment | `payment/payment_screen.dart` | Choose KBZ Pay / Wave Pay / AYA Pay / CB Pay, see amount & account no., **Confirm Payment** |
| Ticket (success) | `ticket/ticket_screen.dart` | "Payment Successful" ticket with trip details & notices |
| My bookings | `booking/booking_screen.dart` | List of all bookings with status |
| Booking details | `booking/booking_detail_screen.dart` | Ticket ID, passenger, seats, price breakdown, **download / print PDF** |
| Profile | `profile/profile_screen.dart` | Menu: View profile, Edit profile, Customer service, FAQ, About app, Logout |
| Edit profile | `profile/edit_profile_screen.dart` | Change name, email, photo, password |

### Admin panel (web)

Login → Dashboard (cards + charts) → left menu: Regions/States · Airlines ·
Cities · Flights · Routes · Trips · Users · Tickets · Payment Records.
Every list page has a table, a search box, an **Add New** button, and
Edit / Delete actions. Screenshots of every page are in the book, Chapter 4
(sections 4.10 – 4.20) and in slides 33 – 43.

---

## 6. How it was made (process)

The project followed the **Waterfall model**
(Requirements → Design → Programming → Testing → Deploying → Maintenance)
over a 13-week internship:

| Month | Work done |
|-------|-----------|
| Month 1 | UI/UX design in **Figma**; **ER diagram** and database design; use-case and system-flow diagrams |
| Month 2 | **Backend** with Laravel: migrations, models, controllers, REST API, admin panel (Breeze + Bootstrap/Tailwind); API testing with **Postman** |
| Month 3 | **Flutter mobile app**: screens, models, services; integration with the API; testing on emulator and real devices |

Team of 6 (backend, mobile, frontend, database, testing). My role: mobile UI
design, backend API development & testing, and frontend–backend integration.

### Tech stack summary

| Layer | Technology |
|-------|-----------|
| Mobile | Flutter 3.x, Dart 3.6, packages: `http`, `shared_preferences`, `intl`, `pdf`, `printing`, `image_picker`, `url_launcher`, `path_provider`, `permission_handler` |
| Backend | PHP 8, Laravel, Breeze (auth), Sanctum tokens, Eloquent ORM |
| Database | MySQL (XAMPP), SQLite for testing, Firebase (notifications) |
| Admin UI | Blade, HTML5, CSS3, JavaScript, Bootstrap, Tailwind CSS, Vite |
| Tools | VS Code, Android Studio, Figma, Postman, Git / GitHub / GitLab CI |

### Hardware used for development
Intel Core i5 / Ryzen 7 or better · 8 GB RAM (16 GB recommended) · 256 GB SSD (512 GB recommended).

---

## 7. Documentation: the Book (Word / PDF) and the PowerPoint

### The Book (internship report) — `Book/…Book.docx` / `.pdf`
Open the `.docx` in **Microsoft Word** (or LibreOffice / Google Docs) to edit,
or the `.pdf` in any PDF viewer to read. Chapters:

1. **Introduction** – what the system is, objectives, motivation
2. **Overview of the Organization** – project summary, tasks, 13-week schedule
3. **System Design** – Admin & User use-case diagrams, ER diagram, system flow
   diagram, Waterfall model, technology background, system / software / hardware requirements
4. **System Implementation** – screenshots and explanation of every mobile screen
   (4.1 – 4.9) and every admin page (4.10 – 4.20)
5. **Conclusion** – experience summary, short-term & long-term recommendations
- **References** – Flutter, Dart, Laravel, MySQL, Firebase, Tailwind docs

`cover_page.docx / .pdf` is the separate title page that goes in front of the report.

### The Presentation — `Book/Airline Ticket System.pptx`
Open in **Microsoft PowerPoint** (or LibreOffice Impress / Google Slides).
47 slides, same order as the book: Abstract → Introduction → Tasks & schedule →
Technologies → Design (use-case, ER, flow, Waterfall) → Requirements →
Implementation screenshots (user app slides 24–32, admin panel slides 33–43) →
Conclusion & recommendations → References → Thank you.

**To present:** open the `.pptx`, press **F5** (from start) or **Shift+F5**
(from current slide). Speaker points for each slide are already written in the
slide text.

---

## 8. Common problems

| Problem | Fix |
|---------|-----|
| App shows "Failed to connect to the server" | Backend not running, wrong IP in `api_constant.dart`, or phone and PC on different networks. Also start Laravel with `--host=0.0.0.0` and allow port 8000 in Windows Firewall. |
| Images / logos don't load in the app | Run `php artisan storage:link` and make sure `baseimageUrl` has no `/api`. |
| `SQLSTATE… Access denied` | Check `DB_USERNAME` / `DB_PASSWORD` in `.env`; start MySQL in XAMPP. |
| Admin panel has no styling | Run `npm install && npm run build`. |
| Booking returns error | Make sure you are logged in (token sent as `Authorization: Bearer …`) and the trip still has the chosen seats free. |
| `flutter pub get` fails | Check Flutter SDK ≥ 3.6 with `flutter --version`, then `flutter clean && flutter pub get`. |

---

## 9. Author

**Bhone Myat Hein (5CS-45)** — University of Computer Studies, Meiktila
Email: mgbhone556@gmail.com
