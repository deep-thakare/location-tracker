# Location Tracker

A simple Android app that keeps a record of where your phone has been.

Once you press **Start**, the app saves your location every 60 seconds and
keeps doing it in the background — even if you lock the phone or close the app.
You can open the history any time to see all the places that were saved.

## What it does

- Save your location (latitude, longitude, time and accuracy) every 60 seconds
- Keep running in the background, when the screen is locked, or after the app is closed
- Show the saved places as a list, with the real area/city name for each one
- Tap any place to see full details and open it in Google Maps
- Show your phone's battery percentage on the home screen

## How to use it

1. Open the app.
2. Press **Start** and allow location and notification access.
   - For best results, choose **"Allow all the time"** for location.
3. Leave it running. New locations get added automatically.
4. Tap the history icon at the top to see everything that was saved.
5. Press **Stop** when you're done.

## How to run the code

You need Flutter installed. Then:

```bash
flutter pub get
flutter run
```

To build an installable file (APK):

```bash
flutter build apk --release
```

The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

## Built with

- Flutter (Dart)
- Hive — saves the locations on the phone
- Geolocator — reads the GPS location
- Provider — manages the app's state
- A small bit of native Android (Kotlin) and iOS (Swift) code to read the battery

## Note

The battery percentage is read using native platform code, not an outside
package. Internet is only used to turn coordinates into place names; if there's
no internet, the app just shows the coordinates instead.
