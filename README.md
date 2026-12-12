# TestLync (`meddev`)

> **Status:** 🚧 **In Active Development** — Features, UI, and backend integrations are currently being built and refined.

TestLync is a cross-platform **Flutter** application for diagnostic test booking and laboratory management, featuring dedicated portals for **Patients**, **Technicians**, and **Admins**.

---

## Features

### Patient Portal
- Browse diagnostic centers and medical tests
- Schedule test bookings with address and time-slot selection
- Online payments via **Razorpay**
- Track booking status and timeline updates
- View and access uploaded medical reports and notifications

### Technician Portal
- View and manage assigned bookings
- Upload diagnostic reports for patients
- Manage technician profile

### Admin Portal
- Dedicated admin authentication and dashboard
- Manage bookings and booking details
- Manage technicians

---

## Tech Stack

- **Framework:** Flutter (Dart SDK `^3.12.2`)
- **Backend & Auth:** Supabase (`supabase_flutter`)
- **Payments:** Razorpay (`razorpay_flutter`)
- **State Management & Routing:** `flutter_riverpod`, `go_router`
- **Utilities & UI:** `google_fonts`, `flutter_dotenv`, `file_picker`, `url_launcher`

---

## Getting Started

1. **Clone the repository:**
   ```bash
   git clone https://github.com/mahendra-24s/testlync.git
   cd testlync
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure environment variables:**
   Create a `.env` file in the project root with your required keys (e.g., Supabase / Razorpay configuration).

4. **Run the app:**
   ```bash
   flutter run
   ```
