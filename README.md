# Smart Vision Journal 📓

AI-powered smart note-taking app — scan text from images with Google ML Kit and summarize with AI automatically.

---

## Architecture

This project follows **Clean Architecture** with 3 clear layers:

```
lib/
├── core/
│   ├── di/           # Dependency Injection (get_it)
│   ├── error/        # Failures & Exceptions
│   └── network/      # Dio client + Interceptors
├── domain/
│   ├── entities/     # Note entity
│   ├── repositories/ # Abstract repository interfaces
│   └── usecases/     # Business logic (GetAllNotes, SaveNote, RecognizeText, SummarizeText, DeleteNote)
├── data/
│   ├── datasources/
│   │   ├── local/    # SQLite (sqflite), SharedPreferences, Hive cache
│   │   └── remote/   # Groq LLM API via Dio
│   ├── models/       # NoteModel + json_serializable generated code
│   └── repositories/ # Repository implementations
└── presentation/
    ├── blocs/        # NoteListBloc, NoteFormBloc, SettingsCubit (flutter_bloc)
    ├── pages/        # HomePage, NoteFormPage, NoteDetailPage, SettingsPage
    ├── routes/       # auto_route router
    └── widgets/      # NoteCard
```

**State Management:** BLoC / Cubit  
**DI:** get_it  
**Error Handling:** dartz `Either<Failure, T>`

---

## Requirements

- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- iOS 12+ / Android 5.0+ (for Google ML Kit)
- A [Groq API key](https://console.groq.com) (free)

---

## Setup

### 1. Clone the repository

```bash
git clone https://github.com/6614110024-bot/smart_vision_journal.git
cd smart_vision_journal
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure environment variables

Create a `.env` file at the project root:

```env
GROQ_API_KEY=your_groq_api_key_here
BASE_URL=https://api.groq.com/openai/v1
```

> ⚠️ Never commit `.env` to Git. It is already listed in `.gitignore`.

### 4. Run the app

```bash
# iOS Simulator
flutter run

# Specific device
flutter run -d <device_id>

# List available devices
flutter devices
```

---

## Features

| Feature | Technology |
|---|---|
| Scan text from image | Google ML Kit (on-device) |
| AI summarize note | Groq API — llama-3.3-70b |
| Offline note storage | SQLite via sqflite |
| AI summary caching | Hive (avoids duplicate API calls) |
| Dark / Light mode | SharedPreferences |
| Animated transitions | Hero widget + AnimatedContainer |
| Navigation | auto_route |

---

## Running Tests

### Unit tests + Widget tests

```bash
flutter test test/unit/ test/widget/
```

Expected output:
```
+9: All tests passed!
```

### Integration test (requires running Simulator or Device)

```bash
flutter test integration_test/app_flow_test.dart
```

The integration test will automatically:
1. Open the app
2. Tap the New Note button
3. Fill in title and content
4. Save the note
5. Verify the note appears in the list

---

## Code Generation

If you modify `NoteModel` or route files, regenerate the code with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Environment Variables

| Key | Description |
|---|---|
| `GROQ_API_KEY` | API key from [console.groq.com](https://console.groq.com) |
| `BASE_URL` | Groq API base URL: `https://api.groq.com/openai/v1` |

---

## Project Dependencies

**Core:**
- `flutter_bloc` — State management
- `get_it` — Dependency injection
- `dartz` — Functional error handling
- `auto_route` — Navigation

**Storage:**
- `sqflite` — Local database (notes)
- `shared_preferences` — Settings (dark mode)
- `hive` / `hive_flutter` — AI summary cache

**Networking & AI:**
- `dio` — HTTP client + interceptors
- `json_annotation` / `json_serializable` — JSON serialization
- `google_mlkit_text_recognition` — On-device OCR
- `image_picker` — Camera / Gallery access
- `flutter_dotenv` — Environment variables

**UI:**
- `flutter_animate` — Animations
- `lottie` — Lottie animations
- `cached_network_image` — Image caching
- `intl` — Date formatting

**Testing:**
- `bloc_test` — BLoC unit testing
- `mocktail` — Mocking
- `integration_test` — End-to-end testing