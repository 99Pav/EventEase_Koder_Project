EventEase - Windows Basic (Flutter + Backend)

Contents:
- backend/               FastAPI + SQLite backend (one-click run)
- frontend_flutter/      Flutter app (basic UI) for Windows desktop
- run_local.bat          Starts backend (installs deps, init DB, runs server)

How to run backend:
1. Install Python 3.10+ and add to PATH.
2. Double-click run_local.bat in project root. It will install backend dependencies and start the server.
3. Open http://127.0.0.1:8000/docs to view API docs.

How to run Flutter frontend (Windows desktop):
1. Install Flutter SDK and enable Windows desktop support. See https://flutter.dev/desktop
2. Open a PowerShell/Command Prompt in frontend_flutter folder.
3. Run `flutter pub get`
4. Run `flutter run -d windows` to launch the desktop app. The app connects to backend at http://127.0.0.1:8000 by default.

Default admin credentials (created on backend init):
- Email: admin@eventease.com
- Password: admin123
