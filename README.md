# My Personal Diary

A local-first Flutter diary with SQLite storage, user accounts, and a pastel interface.

## Run

Install Flutter, then run `flutter create --platforms android,ios .` once from this project folder to generate native platform folders. Run `flutter pub get`, then `flutter run` on an Android or iOS device or emulator.

The app stores user records and diary entries in `personal_diary.db`. Passwords are stored as bcrypt hashes. The signed-in user ID is kept using the platform secure-storage facility; no plaintext password is persisted. Each entry query and mutation is scoped to the current user's ID.