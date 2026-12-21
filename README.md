# WASTELESS

**Give everyday items another life.**

WASTELESS is a Flutter app that helps people reuse and recycle household items. Take a photo or choose one from your gallery. The app tries to identify the item and gives you advice.

## What you can do

- Scan an item with a photo.
- Read recycling and safe disposal tips.
- Find ideas to reuse old items.
- Save ideas and track completed projects.
- Take part in challenges and earn points.
- View your activity and profile.
- Find local collection points on a map.

Photo recognition may not always be correct. Local recycling rules can be different, so check them in your area.

## Run the app

You need Flutter and an Android or iOS device or emulator.

```bash
flutter pub get
flutter devices
flutter run
```

You can also choose a device with `flutter run -d DEVICE_ID`.

## Data

The app uses Firebase for email sign-in. Your profile, photos, saved ideas, points, and activity are stored on your device. They are not synced to the cloud.

The app is built with Flutter and Dart. Main app code is in the `lib` folder.
