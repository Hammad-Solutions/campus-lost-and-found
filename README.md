# Campus Lost & Found

A Flutter noticeboard for campus lost-and-found reports. Search by name, location or description, filter by **Lost** or **Found**, open a report, and add a new one through a validated form.

The sample reports are fictional. New reports are kept in memory for the current session only. This demo does not use accounts, a shared database, or personal contact information.

## Run locally

With Flutter installed:

```sh
flutter pub get
flutter run -d chrome
```

## Checks

```sh
flutter analyze
flutter test
```

Widget tests cover search and details, filters and the empty state, and report validation and submission.
