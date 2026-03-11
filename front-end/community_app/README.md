# Community Help App 🤝

A modern Flutter application that connects people who need help with local volunteers. Built on **Supabase** (auth + Postgres DB) and targeting current stable Flutter / Dart 3.

This app replaces the original Java/PostgreSQL backend of the Vaxjo Volunteers project with a fully cloud-managed Supabase stack, making it easy to run without setting up a local server.

---

## Features

| Screen | What it does |
|---|---|
| **Help Request List** | Browse all open help requests, pull-to-refresh |
| **Create Help Request** | Post a new request with title, description, category, and location |
| **Help Request Detail** | View full details and offer to volunteer |

---

## Supabase Setup

### 1. Create a Supabase project

1. Go to [https://supabase.com](https://supabase.com) and create a free account.
2. Click **New project** and follow the wizard.

### 2. Create the `help_requests` table

Open the **SQL Editor** in your Supabase project and run:

```sql
create table public.help_requests (
  id           uuid        primary key default gen_random_uuid(),
  title        text        not null,
  description  text        not null,
  category     text        not null,
  location     text        not null default '',
  status       text        not null default 'open',
  requester_id uuid        not null references auth.users(id),
  volunteer_id uuid                 references auth.users(id),
  created_at   timestamptz not null default now()
);

-- Enable Row Level Security (recommended)
alter table public.help_requests enable row level security;

-- Allow anyone to read open requests
create policy "Anyone can view open requests"
  on public.help_requests for select
  using (true);

-- Allow authenticated users to insert
create policy "Authenticated users can create requests"
  on public.help_requests for insert
  with check (auth.uid() = requester_id);

-- Allow the volunteer to accept (update) a request
create policy "Authenticated users can accept requests"
  on public.help_requests for update
  using (status = 'open')
  with check (auth.uid() = volunteer_id);
```

### 3. Configure your credentials

1. In your Supabase project go to **Settings → API**.
2. Copy the **Project URL** and the **anon / public** key.
3. Open `lib/supabase_config.dart` and replace the placeholder values:

```dart
const String supabaseUrl = 'https://YOUR-PROJECT-ID.supabase.co';
const String supabaseAnonKey = 'YOUR-ANON-KEY';
```

> ⚠️ **Never commit real credentials to a public repository.** Add
> `lib/supabase_config.dart` to your `.gitignore` (or use environment
> variables / a secrets manager) before sharing your code.

---

## Running the App

### Prerequisites

- [Flutter SDK ≥ 3.x](https://docs.flutter.dev/get-started/install) (stable channel)
- Dart ≥ 3.0 (included with Flutter 3+)
- An iOS Simulator / Android Emulator, or a physical device

### Steps

```bash
# 1. Navigate to this folder
cd front-end/community_app

# 2. Install dependencies
flutter pub get

# 3. List connected devices
flutter devices

# 4. Run the app (replace <device-id> with your target)
flutter run -d <device-id>
```

To run on the **iOS Simulator** specifically:

```bash
# Open the simulator first
open -a Simulator

# Then run Flutter
flutter run -d ios
```

### Analyze the code

```bash
flutter analyze
```

---

## Project Structure

```
community_app/
├── lib/
│   ├── main.dart                   # Entry point; initialises Supabase
│   ├── supabase_config.dart        # 🔑 Edit this with your credentials
│   ├── models/
│   │   └── help_request.dart       # HelpRequest data class
│   ├── services/
│   │   ├── auth_service.dart       # Auth abstraction (stub for now)
│   │   └── help_request_service.dart # CRUD against Supabase
│   └── screens/
│       ├── help_request_list_screen.dart   # Home – list of requests
│       ├── create_help_request_screen.dart # Form to post a request
│       └── help_request_detail_screen.dart # Detail + "Offer to Help"
├── pubspec.yaml
└── README.md                       # ← you are here
```

---

## Roadmap / TODO

- [ ] Replace stub `AuthService` with real Supabase Auth (email + OAuth)
- [ ] Add sign-in / sign-up screens
- [ ] Filter requests by category or location
- [ ] Mark requests as completed
- [ ] Push notifications for new requests via Supabase Realtime
