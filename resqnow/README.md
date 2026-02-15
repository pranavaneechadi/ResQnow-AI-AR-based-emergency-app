# ResQNow

ResQNow is a cross-platform Flutter application focused on improving emergency response by connecting users with emergency services and providing tools for quick assistance.

## Features
- Emergency contact and SOS alerts
- BLE device integration for nearby devices
- User authentication (Firebase)
- In-app chat and voice features

## Folder structure (overview)
- lib/: Flutter app source code
- android/, ios/, macos/, windows/, linux/: platform folders
- backend/: optional backend services (Python/Flask)

## Getting started
1. Clone the repository

```bash
git clone <repo-url>
cd ResQNow
```

2. Install Flutter dependencies

```bash
flutter pub get
```

3. Run the app (device or emulator)

```bash
flutter run
```

## Backend (optional)
If you plan to run the backend service, see `backend/DEPLOYMENT.md` for setup instructions. Make sure to add any environment keys to `backend/.env` (this file is ignored by git).

## Contributing
Please open issues or pull requests. Follow existing code style and add tests where applicable.

## License & Contact
Specify your license here (e.g., MIT). For questions, contact the maintainers or open an issue on the repo.
