# loyaltytruck

Foodtruck app for the book "Practical Flutter and Phoenix" book.

## Foundation included

- `go_router` shell navigation
- Placeholder merchant routes
- Shared Material theme and spacing rules
- Thin `ApiService` plus feature service shells
- Simple model and utility files for future feature work

## Routes

- `/home`
- `/home/transactions`
- `/home/settings`
- `/scan`
- `/result/:id`
- `/details/:id`

## Runtime configuration

The scaffold reads API settings from `--dart-define` values:

```bash
flutter run \
  --dart-define=SERVER_URL=http://localhost:4000 \
  --dart-define=API_BEARER_TOKEN=secret123
```

If those values are not provided, the app falls back to local defaults in
`lib/config/app_config.dart`.
