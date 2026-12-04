# Pemrograman Mobile — 16-Week Flutter Course

**D-IV Teknik Informatika · Politeknik Negeri Malang · Semester 5 (TI-3F)**

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Riverpod](https://img.shields.io/badge/Riverpod-2E7D9A?style=for-the-badge&logo=dart&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)

[![CI](https://img.shields.io/github/actions/workflow/status/athfizh/244107020030-mobile-course/ci.yml?branch=main&style=flat-square&label=CI)](https://github.com/athfizh/244107020030-mobile-course/actions/workflows/ci.yml)
[![GitHub last commit](https://img.shields.io/github/last-commit/athfizh/244107020030-mobile-course?style=flat-square&color=f472b6&label=Last%20Update)](https://github.com/athfizh/244107020030-mobile-course)
[![GitHub repo size](https://img.shields.io/github/repo-size/athfizh/244107020030-mobile-course?style=flat-square&color=60a5fa&label=Repo%20Size)](https://github.com/athfizh/244107020030-mobile-course)

Repository praktikum **Pemrograman Mobile** selama 16 minggu, mengikuti [portal codelab JTI Polinema](https://jti-polinema.github.io/flutter-codelab/). Dimulai dari dasar Flutter dan state management hingga aplikasi **Campus Notify** dengan Clean Architecture, offline-first SQLite, Firebase Cloud Messaging, integrasi Gemini AI, profiling performa, testing, CI/CD, dan security hardening (OWASP Mobile Top 10).

Setiap folder mingguan berdiri sendiri dengan `README.md`, `lib/`, `test/`, `docs/` (bila ada), dan `screenshots/`. Ringkasan portofolio lintas minggu tersedia di [`portfolio-summary.md`](./portfolio-summary.md).

---

## Struktur Repository

```text
244107020030-mobile-course/
├── 01-week-1-mobile-development-ecosystem-flutter-refresh/
├── 02-week-2-declarative-ui-responsive-design/
├── 03-week-3-navigation-state-management/
├── 04-week-4-networking-rest-api/
├── 05-week-5-local-storage-offline-first/
├── 06-week-6-authentication-security-fcm/
├── 07-week-7-clean-architecture/
├── 08-week-8-mid-project-review/
├── 09-week-9-ai-assisted-development/
├── 10-week-10-ai-feature-integration/
├── 11-week-11-performance-optimization/
├── 12-week-12-testing-quality-assurance/
├── 13-week-13-ci-cd-automation/
├── 14-week-14-deployment-monitoring/
├── 15-week-15-secure-mobile-development/
├── 16-week-16-final-project-expo/
├── notes/
│   ├── learning-journal/
│   ├── reflections/
│   └── resources/
├── .github/workflows/
├── portfolio-summary.md
└── README.md
```

---

## Kurikulum Mingguan

| Week | Topik | Fokus Implementasi | Direktori | Status |
|---|---|---|---|---|
| 01 | Ecosystem & Flutter Refresh | Arsitektur Flutter, Dart fundamentals, setup environment | [Week 1](./01-week-1-mobile-development-ecosystem-flutter-refresh) | Selesai |
| 02 | Declarative UI & Responsive Design | Widget composition, layout responsif, Material theme | [Week 2](./02-week-2-declarative-ui-responsive-design) | Selesai |
| 03 | Navigation & State Management | GoRouter, Riverpod, loading/error/success state | [Week 3](./03-week-3-navigation-state-management) | Selesai |
| 04 | Networking & REST API | Dio, JSON serialization, repository & error handling | [Week 4](./04-week-4-networking-rest-api) | Selesai |
| 05 | Local Storage & Offline-First | SharedPreferences, SQLite (`sqflite`), caching pattern | [Week 5](./05-week-5-local-storage-offline-first) | Selesai |
| 06 | Authentication, Security & FCM | Auth flow, Firebase Cloud Messaging real-time notification | [Week 6](./06-week-6-authentication-security-fcm) | Selesai |
| 07 | Clean Architecture | SOLID, separation of concerns, use case, DI | [Week 7](./07-week-7-clean-architecture) | Selesai |
| 08 | Mid Project Review | Code review, GitFlow, PR hygiene, static analysis | [Week 8](./08-week-8-mid-project-review) | Selesai |
| 09 | AI-Assisted Development | Responsible AI coding & output verification | [Week 9](./09-week-9-ai-assisted-development) | Selesai |
| 10 | AI Feature Integration | Google Gemini API (streaming SSE) di dalam aplikasi | [Week 10](./10-week-10-ai-feature-integration) | Selesai |
| 11 | Performance Optimization | DevTools profiling, widget rebuild tuning, lazy loading | [Week 11](./11-week-11-performance-optimization) | Selesai |
| 12 | Testing & Quality Assurance | Unit test, widget test, integration test | [Week 12](./12-week-12-testing-quality-assurance) | Selesai |
| 13 | CI/CD & Automation | GitHub Actions pipeline, release APK/AAB artifact | [Week 13](./13-week-13-ci-cd-automation) | Selesai |
| 14 | Deployment & Monitoring | Beta release management, Crashlytics & Analytics | [Week 14](./14-week-14-deployment-monitoring) | Selesai |
| 15 | Secure Mobile Development | OWASP Mobile Top 10, `flutter_secure_storage`, obfuscation | [Week 15](./15-week-15-secure-mobile-development) | Selesai |
| 16 | Final Project Expo | Final demo, architecture review, retrospective | [Week 16](./16-week-16-final-project-expo) | Coming Soon |

---

## Continuous Integration

Workflow [`.github/workflows/ci.yml`](./.github/workflows/ci.yml) berjalan otomatis pada setiap push dan pull request ke `develop` dan `main`:
- Menjalankan `flutter analyze`, `dart format --set-exit-if-changed lib test`, dan `flutter test` untuk Week 8–15.
- Pada Week 13, membangun artefak release `APK` dan `AAB` (retensi 7 hari).

---

## Tech Stack

| Kategori | Teknologi / Pustaka |
|---|---|
| **Language & SDK** | Dart 3.13.2 · Flutter 3.47.2 (stable) |
| **State & Routing** | Riverpod (`flutter_riverpod`), GoRouter |
| **Networking & Storage** | Dio, SQLite (`sqflite`), SharedPreferences, `flutter_secure_storage` |
| **Backend & AI** | Firebase (Auth, FCM, Crashlytics, Analytics), Google Gemini API (SSE) |
| **Quality & CI/CD** | `flutter_test`, `flutter analyze`, `dart format`, GitHub Actions |

---

## Cara Menjalankan

Folder platform (`android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/`) tidak di-commit karena masuk `.gitignore`. Jalankan `flutter create .` di folder week yang dituju setelah clone (perintah ini tidak menimpa `lib/`, `test/`, maupun `docs/`):

```bash
git clone https://github.com/athfizh/244107020030-mobile-course.git
cd 244107020030-mobile-course/15-week-15-secure-mobile-development

flutter pub get
flutter create . --platforms=android,ios
flutter run
```

Menjalankan pemeriksaan kualitas:

```bash
flutter analyze --fatal-infos
dart format --set-exit-if-changed lib test
flutter test
```

---

## Author

**Athaulla Hafizh** — D-IV Teknik Informatika, Politeknik Negeri Malang

[![Email](https://img.shields.io/badge/Email-D14836?style=flat-square&logo=gmail&logoColor=white)](mailto:athaullahafizh@gmail.com)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/athaullahafizh/)
[![Portfolio](https://img.shields.io/badge/Portfolio-111111?style=flat-square&logo=googlechrome&logoColor=white)](https://athfizh.github.io/portofolio-athaulla-hafizh/)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/athfizh)
