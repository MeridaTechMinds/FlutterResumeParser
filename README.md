# Full-Stack Resume Parser & Management Application

A production-ready Full-Stack application featuring a **Django REST Framework** backend with a deterministic Regex parsing engine and a **Flutter** frontend.

---

## 📁 Repository Project Structure

```text
resumereading_app/
├── backend/                  # Django REST Framework Backend
│   ├── manage.py             # Django management CLI
│   ├── db.sqlite3            # SQLite Database
│   ├── media/                # Stored PDF resumes
│   ├── backend/              # Django settings, WSGI, ASGI, Root URLs
│   │   ├── settings.py
│   │   └── urls.py
│   └── resumes/              # Resumes App (Models, Views, Serializers, Parsers)
│       ├── models.py         # Resume Data Model & file cleanup logic
│       ├── parsers.py        # Regex & Heuristic parsing engine
│       ├── serializers.py    # DRF Serializers with auto-parsing integration
│       ├── views.py          # DRF ModelViewSet (POST, GET, PATCH, DELETE)
│       └── urls.py           # API Router (/api/resumes/)
│
└── frontend/                 # Flutter Application Frontend
    ├── pubspec.yaml          # Flutter dependencies
    ├── lib/
    │   ├── main.dart         # Entry point & App theme configuration
    │   ├── models/           # Data models (resume.dart)
    │   ├── services/         # ApiService (Dio HTTP client with upload progress)
    │   ├── providers/        # ResumeProvider (State management)
    │   ├── theme/            # AppTheme (Dark mode design system & typography)
    │   ├── widgets/          # Custom UI components (cards, toasts, stats)
    │   └── screens/          # Main Navigation, Home, Upload, Resumes, PdfViewer
    └── test/                 # Flutter tests
```

---

## 🚀 How to Run Backend & Frontend

### 1. Run the Django Backend (`backend/`)
```bash
cd backend
python manage.py migrate
python manage.py runserver 8000
```
- API Base URL: `http://127.0.0.1:8000/api/resumes/`

### 2. Run the Flutter Frontend (`frontend/`)
```bash
cd frontend
flutter pub get
flutter run -d chrome     # Run on Web Browser
# OR
flutter run -d windows    # Run on Windows Desktop
```

---

## 🔗 How They Are Connected
- The Flutter `ApiService` ([`lib/services/api_service.dart`](file:///c:/Antigravity%20p/resume_reader_app/resumereading_app/frontend/lib/services/api_service.dart)) connects directly to the Django REST endpoints at `http://127.0.0.1:8000/api/resumes/` (or `http://10.0.2.2:8000/api/resumes/` for Android Emulators).
- Uploading a PDF in Flutter triggers the Django regex parser automatically on `POST /api/resumes/`, returning parsed details (`name`, `email`, `phone`, `applied_role`, `submission_date`) in JSON format.
- Viewing a resume renders the stored PDF directly from Django's `/media/resumes/...` URL using Syncfusion PDF viewer.
