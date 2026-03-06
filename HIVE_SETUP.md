# Hive Setup Instructions

## Step 1: Generate Hive Adapters

After adding the models, you need to generate the Hive adapters. Run:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate the adapter files:
- `lib/models/pdf_document.g.dart`
- `lib/models/activity.g.dart`
- `lib/models/user_data.g.dart`
- `lib/models/user_credentials.g.dart`

## Step 2: Verify Generated Files

Make sure these files are generated:
- `lib/models/pdf_document.g.dart`
- `lib/models/activity.g.dart`
- `lib/models/user_data.g.dart`
- `lib/models/user_credentials.g.dart`

## Step 3: Run the App

After generating the adapters, the app should work correctly with Hive storage.

## Troubleshooting

If you get errors about missing adapters:
1. Make sure `hive_generator` and `build_runner` are in `dev_dependencies`
2. Run `flutter pub get`
3. Run the build_runner command above
4. Restart your IDE/editor
