# Sports Booking App (Flutter + FastAPI)

Aplikasi *full-stack* pemesanan lapangan olahraga yang menggabungkan aplikasi mobile **Flutter** (dengan pola *Clean Feature Architecture* & BLoC) bersama backend REST API **Python FastAPI** dan database **MySQL**.

## Fitur Utama

- **Autentikasi Pengguna:** registrasi dan login dengan password hashing (`bcrypt`) serta token JWT (`python-jose`), dilengkapi halaman `Splash`, `Login`, dan `Register`.
- **Eksplorasi Lapangan:** daftar lapangan olahraga (`home_screen.dart`) dan halaman detail fasilitas serta harga (`field_detail_screen.dart`).
- **Pemesanan & Ringkasan Booking:** alur pemesanan lapangan dengan status booking (`pending`, `confirmed`, `cancelled`, `completed`) dan halaman ringkasan (`booking_summary_screen.dart`).
- **State Management Terstruktur:** memisahkan *data layer* (model & repository) dan *presentation layer* menggunakan `flutter_bloc` + `equatable`.
- **Skrip Database Siap Pakai:** menyertakan skrip pembuatan skema tabel (`create_database.sql`) dan data awal (`seed_data.sql`).

## Tech Stack

- **Mobile Client (`flutter_app/`):** Flutter (Dart `>=3.0.0`), `flutter_bloc`, `equatable`, `dio`, `go_router`, `shared_preferences`, `cached_network_image`, `carousel_slider`, `google_fonts`, `flutter_svg`, `intl`
- **Backend API (`backend/`):** Python, FastAPI (`0.104.1`), Uvicorn, SQLAlchemy, MySQL (`mysql-connector-python`), `python-jose` (JWT), `passlib[bcrypt]`, Pydantic
- **Database (`scripts/`):** MySQL

## Struktur Proyek

```text
sports-booking-app/
├── backend/
│   ├── main.py                 # Entry point FastAPI, model SQLAlchemy, autentikasi JWT, & endpoint
│   └── requirements.txt        # Dependensi Python backend
├── flutter_app/
│   ├── pubspec.yaml
│   └── lib/
│       ├── core/               # API service (Dio) & tema aplikasi
│       └── features/           # Modul auth, home, booking, dan splash (data + bloc + pages)
└── scripts/
    ├── create_database.sql     # Skema tabel MySQL
    └── seed_data.sql           # Data dummy awal lapangan & pengguna
```

## Cara Menjalankan

### 1. Setup Database MySQL
Buat database `sports_booking_db`, lalu jalankan `scripts/create_database.sql` dan `scripts/seed_data.sql` melalui MySQL CLI atau phpMyAdmin.

### 2. Jalankan Backend FastAPI
```bash
cd backend
python -m venv venv
# Windows: venv\Scripts\activate | Linux/macOS: source venv/bin/activate
pip install -r requirements.txt
```
Sesuaikan `DATABASE_URL` dan `SECRET_KEY` di `backend/main.py` (disarankan menggunakan environment variable untuk produksi), lalu jalankan:
```bash
uvicorn main:app --reload
```
Dokumentasi API otomatis tersedia di `http://127.0.0.1:8000/docs`.

### 3. Jalankan Aplikasi Flutter
```bash
cd flutter_app
flutter pub get
```
Sesuaikan base URL backend di `lib/core/services/api_service.dart`, lalu jalankan:
```bash
flutter run
```

---

Proyek oleh [Muhammad Qodri (@QiuuDev)](https://github.com/QiuuDev)
