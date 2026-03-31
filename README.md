# Class Notes — Teacher Portal

Teacher portal implementation with role-based routing in a single Flutter app.

## Run

Set Supabase credentials in `.env` at project root:

```dotenv
SUPABASE_URL=YOUR_URL
SUPABASE_ANON_KEY=YOUR_KEY
```

Then run:

```bash
flutter run
```

Optional fallback: pass values with `--dart-define`.

```bash
flutter run \
	--dart-define=SUPABASE_URL=YOUR_URL \
	--dart-define=SUPABASE_ANON_KEY=YOUR_KEY
```

Without these values, the app still opens but login is disabled.

## Supabase setup

Run SQL in [supabase/teacher_portal.sql](supabase/teacher_portal.sql) to:

- add `profiles.role` with default `'student'`
- ensure `handle_new_user()` inserts `role: 'student'`

Promote teachers manually by setting `profiles.role = 'teacher'`.

## Implemented pages

- Role-based auth gate in [lib/main.dart](lib/main.dart)
- Login in [lib/pages/login_page.dart](lib/pages/login_page.dart)
- Teacher shell and tabs in [lib/pages/teacher](lib/pages/teacher)
