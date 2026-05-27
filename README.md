# innaccel_assignment

Reads Fetal Lite sensor data from the bundled log file, decodes four channels in background isolates, and shows every 100th sample while a promo video loops.

## Run

```bash
cd innaccel_assignment
flutter pub get
flutter run
```

First build is slow because of the ~77MB video asset under `assets/`.

## Assets

- `assets/input-sattva-2018-Sep-18-10-17-01.txt` — sensor log
- `assets/promotional_video.mp4` — loops on the home screen

## Data

Each sample is `!` + 2-char id + four 6-digit hex channel values. Hex is parsed as an integer and shown as a double (no voltage scaling).

Playback runs at 1000 samples/sec. The UI updates on indices 0, 100, 200, … (~10/sec). A reader isolate parses the file; four decoder isolates handle one channel each.

## Tests

```bash
flutter test
```
