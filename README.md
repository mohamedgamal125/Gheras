# Gheras

A management system for a Quran memorization center. It enables the Sheikh to manage students, groups, recitation sessions, and evaluations, while each student can track their memorization progress and next assignment from their phone.

<p align="center">
  <img src="screenshots/icon_full.png" width="120" alt="Gheras app icon"/>
</p>

---

## 1. Overview

| Item | Details |
|---|---|
| Project type | Mobile application (Android first) |
| Users | Sheikh (center administrator) and students |
| Number of centers | One center |
| Language and direction | Arabic, fully RTL |
| UI | Emerald and gold theme, Amiri headings, Cairo body text, and dark mode |
| Current status | Core MVP completed: Phases 0–5 |

### Goal

Replace notebooks, paper records, and WhatsApp messages with an organized digital system that clearly shows students what they need to do and saves the Sheikh time managing the center.

---

## 2. Technology Stack

| Layer | Technology |
|---|---|
| Application | Flutter (Android) |
| State management | Cubit (`flutter_bloc`) |
| Architecture | Clean Architecture (domain / data / presentation) |
| Dependency injection | `get_it` |
| Error handling | `fpdart` (`Either<Failure, T>`) |
| Navigation | `go_router` (with role-based guards) |
| Database | Supabase (PostgreSQL) |
| Authentication | Supabase Auth |
| Authorization | Row Level Security (RLS) |
| Secure operations | Supabase Edge Functions |

---

## 3. Architecture

```text
Page → Cubit → UseCase → Repository (interface in domain)
                              ↑ implemented in data
                  RepositoryImpl → RemoteDataSource → Supabase
```

- `domain`: Entities, repository interfaces, and use cases, with no dependency on Flutter or Supabase.
- `data`: JSON models, data sources, and repository implementations.
- `presentation`: Cubits and screens.
- Cubits interact only with use cases and never access Supabase directly.

### Folder Structure

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/        Application configuration
│   ├── di/            Dependency injection
│   ├── error/         Failures and guardCall
│   ├── router/        Routes and role-based guards
│   ├── theme/         Colors and themes
│   ├── utils/         Formatting utilities
│   └── widgets/       Shared UI components
└── features/
    ├── auth/
    ├── students/
    ├── groups/
    ├── memorization/
    ├── student_home/
    └── dashboard/
```

---

## 4. Database

| Table | Purpose |
|---|---|
| `profiles` | User accounts and roles (`sheikh` / `student`) |
| `center_settings` | Center settings (single row) |
| `surahs` | The 114 Quran chapters and their verse counts (used to validate verse ranges) |
| `students` | Student information |
| `groups` | Groups, including meeting days and times |
| `group_students` | Student membership in a group, with membership history (`left_at`) |
| `memorization_assignments` | Memorization and revision assignments |
| `memorization_sessions` | Recitation sessions |
| `evaluations` | Evaluations (quick or detailed, scored out of 10) |

### Database Functions

| Function | Purpose |
|---|---|
| `is_sheikh()` / `current_student_id()` | Identify the current user in security policies |
| `set_student_active()` | Deactivate or reactivate a student (account and group membership together) |
| `assign_student_group()` | Move a student between groups while preserving membership history |
| `save_recitation()` | Save the session, evaluation, and next assignment in a single operation |
| `student_progress()` | Calculate session count, memorized verses, and average evaluation |

---

## 5. Security and Permissions

- RLS is enabled on all tables. Anonymous users have no access.
- **Sheikh:** Full control over the center's data.
- **Student:** Can only read their own data and cannot modify anything.
- **Student accounts:** Created only by the Sheikh through an Edge Function. Self-registration is not available.
- **Role assignment:** Every new user is assigned the `student` role by default. The role cannot be elevated from the app.
- **`service_role` key:** Used only inside Edge Functions and never included in the app.
- **Student login:** Students sign in with a username instead of an email. The username is internally converted to `username@students.rafiq.app`.

### Edge Functions

| Function | Purpose |
|---|---|
| `create-student` | Creates the student's authentication account and database record together, with rollback if creation fails |
| `reset-student-password` | Allows the Sheikh to reset a student's password |

---

## 6. Screens and Features

### 6.1. Login and App Launch

<table>
  <tr>
      <b>Gheras – Animated Splash Screen</b>

  <p align="center">
  <img src="screenshots/00-splash.gif" width="250" alt="Gheras Splash Screen">

</p>
    <td align="center"><img src="screenshots/02-login.png" width="230"/><br/>Login</td>
    <td align="center"><img src="screenshots/03-forgot-password.png" width="230"/><br/>Password recovery</td>
  </tr>
</table>

- Animated splash screen featuring a golden ring and an eight-pointed star. It is displayed for at least 2.8 seconds.
- The Sheikh signs in using an email address; students sign in using a username.
- Email-based password recovery is available to the Sheikh only. Students must ask the Sheikh to reset their passwords.
- Deactivated accounts cannot sign in.

### 6.2. Sheikh Dashboard

<table>
  <tr>
    <td align="center"><img src="screenshots/04-shakh-home.png" width="230"/><br/>Dashboard</td>
  </tr>
</table>

### 6.3. Student Management

<table>
  <tr>
    <td align="center"><img src="screenshots/05-shakh-students.png" width="230"/><br/>Student list</td>
    <td align="center"><img src="screenshots/09-shakh-add-student.png" width="230"/><br/>Add student</td>
    <td align="center"><img src="screenshots/19-student-profile.png" width="230"/><br/>Student profile</td>
  </tr>
</table>

- Search by name, phone number, or username, with filters for Active / Inactive / All.
- Add, edit, deactivate, and reactivate students; reset student passwords.
- Deactivation removes the student from their group and prevents them from signing in, while preserving their membership history.

### 6.4. Group Management

<table>
  <tr>
    <td align="center"><img src="screenshots/06-shakh-groups.png" width="230"/><br/>Group list</td>
    <td align="center"><img src="screenshots/08-shakh-add-group.png" width="230"/><br/>Add group</td>
    <td align="center"><img src="screenshots/07-shakh-groups-details.png" width="230"/><br/>Group details</td>
  </tr>
</table>

- Set the meeting days and times for each group and add multiple students at once.
- A student can belong to only one active group at a time. Transfers preserve the membership history.

### 6.5. Recitation, Evaluation, and Next Assignment

<table>
  <tr>
    <td align="center"><img src="screenshots/11-pick-student.png" width="230"/><br/>Select student</td>
    <td align="center"><img src="screenshots/10-shakh-record-.png" width="230"/><br/>Record recitation</td>
    <td align="center"><img src="screenshots/16-session-details.png" width="230"/><br/>Detailed evaluation</td>
  </tr>
</table>

- Select a Surah using a searchable list. Verse ranges are validated against the total number of verses in that Surah.
- Session statuses: Recited, Not Recited, Needs Repetition, and Mastered.
- Quick evaluation (one overall grade) or detailed evaluation (five scores out of 10, with the overall grade calculated from their average).
- A new assignment replaces the previous assignment of the same type (New Memorization / Revision). The previous assignment is retained with a cancelled status.
- The app can automatically suggest the next verses in the same Surah.
- Everything is saved in a single operation, preventing a session from being saved without its evaluation.

<table>
  <tr>
    <td align="center"><img src="screenshots/15-history.png" width="230"/><br/>Recitation history</td>
    <td align="center"><img src="screenshots/16-session-details.png" width="230"/><br/>Session details</td>
  </tr>
</table>

### 6.6. Student Interface

<table>
  <tr>
    <td align="center"><img src="screenshots/17-student-home.png" width="230"/><br/>Student dashboard</td>
    <td align="center"><img src="screenshots/18-student-history.png" width="230"/><br/>Student history</td>
    <td align="center"><img src="screenshots/19-student-account.png" width="230"/><br/>Student account</td>
  </tr>
</table>

- Displays required memorization and revision assignments with their due dates (Today / Tomorrow / Overdue).
- Shows the latest evaluation and the Sheikh's notes.
- Memorization progress is calculated in the database based on the number of unique verses memorized. Reciting the same verses again does not count them twice.
- Students can change their own passwords.


## 7. Visual Identity

| Element | Value |
|---|---|
| Emerald green | `#0F5C47` |
| Gold | `#C9A24B` |
| Ivory background | `#FAF7F0` |
| Error color | `#B3412F` |
| Heading font | Amiri |
| Body font | Cairo |

---

## 8. Running the App

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

### Supabase Setup

1. Disable **Confirm email** and disable **Allow new users to sign up**.
2. Run the SQL scripts in order: tables, Surah data, database functions, then RLS policies.
3. Deploy the `create-student` and `reset-student-password` Edge Functions.
4. Create the Sheikh's account and set its role to `sheikh`.

---

## 9. Roadmap

| Phase | Scope | Status |
|---|---|---|
| 0 | Foundation and project setup | ✅ Completed |
| 1 | Database and security | ✅ Completed |
| 2 | Authentication and roles | ✅ Completed |
| 3 | Students and groups | ✅ Completed |
| 4 | Recitation, evaluation, and next assignment | ✅ Completed |
| 5 | Student interface (MVP completion) | ✅ Completed |
| 6 | Attendance tracking | ⏳ Next |
| 7 | Subscriptions and payments | ⏳ Planned |
| 8 | Notifications (FCM) | ⏳ Planned |
| 9 | Statistics dashboard and reports (PDF / Excel) | ⏳ Planned |
| 10 | Advanced features (parents/guardians, multiple teachers, certificates) | ⏳ Planned |

---

## 10. Required Screenshots

Place the images in the `screenshots/` folder alongside this file, using the following filenames:

| File | Screen |
|---|---|
| `07-student-profile.png` | Student profile |

| `17-student-home.png` | Student dashboard |
| `18-student-history.png` | Student history |
| `19-student-account.png` | Student account |

