# Class Notes — Teacher Portal

## Overview
This module implements the teacher experience within the Class Notes ecosystem. It relies on the same Flutter codebase but surfaces dedicated controls and navigation for users with the `teacher` role, enabling them to eventually manage subjects, units, and associated resources.

## Features
- **Role-gated access:** Auth flow inspects `profiles.role` and redirects teachers into the `TeacherShellPage`, preventing student accounts from reaching admin surfaces.
- **Shared login:** Reuses the same Supabase credential management and authentication UI as the student app for consistency.
- **Modular teacher shell:** Tabs within `lib/pages/teacher/` prepare the portal for CRUD operations, uploads, and analytics once backend writes are added.

## Backend Integration
- **Supabase configuration:** Both the teacher portal and student app consume `SUPABASE_URL`/`SUPABASE_ANON_KEY` supplied via `.env` or `--dart-define`.
- **Schema adjustments:** `teacher/supabase/teacher_portal.sql` augments `public.profiles` with a non-null `role` column (defaulting to `student`) and redefines the `handle_new_user()` trigger to insert/update profiles with metadata supplied by Supabase Auth.
- **Teacher promotion:** Admins manually set `profiles.role = 'teacher'` inside Supabase so the Flutter gate can surface the teacher shell; this keeps the backend flexible while the UI matures.

## Setup
### Environment
Create a `.env` at the project root (or pass via `--dart-define`):
```env
SUPABASE_URL=https://<your-project>.supabase.co
SUPABASE_ANON_KEY=<anon-key>
```

### Installation & Run
```bash
cd teacher
flutter pub get
flutter run
```
The app still boots without credentials, but login and Supabase reads will remain disabled until valid keys are configured.

### Optional launch (avoid storing credentials)
```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<your-project>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

## Supabase SQL
Apply the SQL in `teacher/supabase/teacher_portal.sql` via the Supabase SQL editor to ensure:
1. `profiles.role` exists with `DEFAULT 'student'`.
2. `handle_new_user()` creates/refreshes a matching profile row on every auth signup.

## Next Steps
- Expand the teacher shell with uploads for notes/past papers.
- Wire Supabase mutations so teachers can seed subjects/units.
- Introduce RBAC policies to protect management endpoints as new backend features are added.
