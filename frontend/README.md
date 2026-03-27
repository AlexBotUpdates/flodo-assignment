# Flodo — Task Management App

A production-quality Flutter + FastAPI Task Management application.

---

## Architecture

**Track: Full-Stack Builder**  
**State Management:** Riverpod (AsyncNotifier + Notifier)  
**Pattern:** Feature-based MVVM  
**Database:** SQLite (via Python sqlite3, server-side)

```
Flodo/
├── backend/          # FastAPI + SQLite
│   ├── main.py
│   └── requirements.txt
└── frontend/         # Flutter app
    └── lib/
        ├── main.dart
        ├── models/         task.dart, task_status.dart, draft_task.dart
        ├── services/       api_service.dart (HTTP), task_repository.dart
        ├── state/          task_notifier.dart, draft_notifier.dart
        ├── screens/        home/, task_form/
        ├── widgets/        task_card/, status_badge, highlight_text, empty_state
        └── theme/          flodo_theme.dart
```

---

## Setup Instructions

### 1 — Backend (Python FastAPI)

```bash
cd backend

# Create a virtual environment
python -m venv venv

# Activate it
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Start the server
python main.py
# Server runs at http://localhost:8000
```

### 2 — Frontend (Flutter)

```bash
cd frontend

# Install Flutter dependencies
flutter pub get

# Run on a connected device or emulator
flutter run
```

> **Windows Developer Mode:** Enable it in Settings → System → For Developers to allow Flutter plugin symlinks.

---

## Features

| Feature | Status |
|---|---|
| Task CRUD via REST API | ✅ |
| SQLite persistence (backend) | ✅ |
| Blocked-by logic (greyed out) | ✅ |
| Draft persistence on minimize | ✅ |
| Debounced search 300ms | ✅ |
| Search text highlighting | ✅ (Stretch Goal) |
| Status filter chips | ✅ |
| 2-sec async delay + loading state | ✅ |
| Save button disabled during submit | ✅ |
| API error handling + Retry | ✅ |

---

## Track & Stretch Goal

- **Track:** Full-Stack Builder (Flutter + FastAPI + SQLite)
- **Stretch Goal:** Debounced Autocomplete Search with match highlighting

---

## AI Usage

Built with **Antigravity AI** (Google DeepMind) using:
- **Dart MCP** — project setup, analysis, hot reload
- **Stitch MCP** — Indigo Flow design system generation

### Most helpful prompts
> _[Add your notes here]_

### Examples of AI errors and fixes
> _[Add your notes here]_
