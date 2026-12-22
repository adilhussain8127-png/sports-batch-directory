# Mini Sports Batch Directory

A 2-screen Flutter app backed by a Node.js (Express) REST API and MongoDB.
Users can view coaching batches, filter them by sport, add new batches and book seats.

## Demo

**[Watch the 2-minute demo video](https://drive.google.com/file/d/1UNFLPKVM6PW2_6n02hjtqK8or7bpWOZx/view?usp=sharing)**

It shows: filtering by sport, form validation, creating a batch, the data in MongoDB Atlas,
booking seats until the batch is **Full**, and the data persisting after the app is reopened.

```
/backend   Node.js + Express + Mongoose API
/mobile    Flutter app (http package)
```

---

## 1. Backend

### Requirements
- Node.js 18 or newer
- A MongoDB database (free MongoDB Atlas cluster or local MongoDB)

### Setup
```bash
cd backend
npm install
cp .env.example .env      # Windows: copy .env.example .env
```

Open `.env` and set your values:

| Variable      | Example                                             |
|---------------|-----------------------------------------------------|
| `PORT`        | `5000`                                              |
| `MONGODB_URI` | `mongodb+srv://user:pass@cluster.mongodb.net/sports_batches` |

### Run
```bash
npm start          # or: npm run dev  (auto-restart on file changes)
npm run seed       # optional: adds sample batches (clears existing ones)
```

Check it works: open http://localhost:5000/api/health → `{"status":"ok"}`

### API

| Method | Route                     | Description |
|--------|---------------------------|-------------|
| POST   | `/api/batches`            | Create a batch. Returns `400` with a clear message if a field is missing or invalid. |
| GET    | `/api/batches`            | List all batches (newest first). Optional `?sport=Cricket` filter (case-insensitive). |
| PATCH  | `/api/batches/:id/book`   | Book 1 seat. Returns `400 "Batch is full"` when no seats are left, `404` if the batch doesn't exist. |

**Batch fields:** `coachName` (string, required), `sport` (string, required), `monthlyFee` (number > 0),
`sessionDays` (array, at least 1 of Mon–Sun), `maxSlots` (whole number ≥ 1), `bookedSlots` (defaults to 0).

Example request:
```bash
curl -X POST http://localhost:5000/api/batches \
  -H "Content-Type: application/json" \
  -d '{"coachName":"Rahul","sport":"Cricket","monthlyFee":2000,"sessionDays":["Mon","Wed"],"maxSlots":10}'
```

**Booking is race-safe:** the "is a seat free?" check and the `+1` happen in a single
`findOneAndUpdate` call, so two users booking the last seat at the same time can't overbook.

---

## 2. Mobile app

### Requirements
- Flutter (stable) with the Android toolchain (`flutter doctor` shows ✓ for Android)
- An Android emulator or a real Android phone

### Setup
```bash
cd mobile
flutter create . --platforms=android,windows --project-name sports_batch_directory
flutter pub get
```
`flutter create .` generates the platform folders and keeps the existing `lib/` code.

Then allow network access to the local server in `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<application
    android:usesCleartextTraffic="true"
    ... >
```

### Configure the server address
The base URL lives in one place: `lib/config/api_config.dart`.

It is chosen automatically:

| Where the app runs      | Base URL                                   |
|-------------------------|--------------------------------------------|
| Android emulator        | `http://10.0.2.2:5000`                     |
| Windows (.exe)          | `http://localhost:5000`                    |
| Real phone (same Wi-Fi) | pass your PC's Wi-Fi IP (see below)        |

To override it without editing code:
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.5:5000
```
(Find your PC's IP with `ipconfig` on Windows. Allow Node.js through Windows Firewall if a phone can't connect.)

### Run
```bash
flutter run
```

### Features
- **Batch List:** coach, sport, fee, days, "3 / 10 Filled"; sport filter chips (All, Cricket, Badminton, Football)
  that query the backend; loading spinner; error screen with **Retry**; pull to refresh;
  **Book Seat** button that updates the count and turns into a disabled **Full** button.
- **Add Batch:** opened from the **+** button; validated form (no empty fields, fee > 0, slots ≥ 1,
  at least one day); returns to the list, which refreshes to show the new batch.

### Project structure
```
mobile/lib/
  main.dart                    App entry
  config/api_config.dart       Base URL (single place)
  config/constants.dart        Sports and weekdays
  models/batch.dart            Batch model + JSON
  services/batch_service.dart  All HTTP calls + error handling
  screens/batch_list_screen.dart
  screens/add_batch_screen.dart
  widgets/batch_card.dart
```
