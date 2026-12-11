# Meta (Facebook) SDK

The app logs Meta app events (install / app open, registration, product viewed, add to cart,
add to wishlist, search, checkout started, purchase) for Facebook and Instagram ads.

Everything is controlled from **admin › Meta SDK**. Until it is set up, the SDK stays asleep:
no network calls, no events, no advertising ID.

## How it is switched on

1. Create an app at developers.facebook.com and add the Android platform:
   - package `in.takshallinone.app`
   - class `com.example.taksh_e_commerce.MainActivity`
2. Build the app with the App ID and Client Token. Neither is a secret. Use any one of these:
   - environment: `META_APP_ID=123456789012345 META_CLIENT_TOKEN=abc123... flutter build appbundle`
   - `android/local.properties`: lines `META_APP_ID=...` and `META_CLIENT_TOKEN=...`
   - the app's `.env` (project root): lines `META_APP_ID=...` and `META_CLIENT_TOKEN=...`
   - CI: repository **variables** (not secrets) `META_APP_ID` and `META_CLIENT_TOKEN`. Both workflows pass them.
3. Give the backend the same App ID. Use either of these:
   - admin › Meta SDK: save the App ID, tick the events and switch **App events** on;
   - the backend `.env`: `META_APP_ID=...`, plus optionally `META_ENABLED=true`. Then run `php artisan config:clear`.

   A value saved in admin wins. An empty admin field uses the backend `.env`. The same goes for
   `META_CLIENT_TOKEN`, `META_DATASET_ID`, `META_CAPI_TOKEN` and `META_TEST_EVENT_CODE`.
   Until the admin page is saved once, the on/off switches follow `META_ENABLED` and
   `META_CAPI_ENABLED`. Left empty, each one means "on when its IDs are set".

At start-up the app reads `GET /api/meta/config`. It wakes the SDK only when admin has it on
**and** the App ID there equals the one built into the app. If the App ID was missing at build
time, the build uses `0` and the SDK never wakes.

## Purchase from the server (optional)

Admin › Meta SDK › Conversions API: add the Dataset ID and an access token. The server then
sends one Purchase per order:
- a cash order, when it is placed;
- an online order, when its payment is received.

The event_id is `order_<id>`, so Meta keeps one Purchase per order. While this is on, the app
does not log Purchase itself.

## Notes

- Android only for now. On iOS the SDK is kept asleep through `Info.plist`.
- Plugin `facebook_app_events` is pinned to 0.31.1. Version 0.32 and later need iOS 15 and Flutter 3.41.
- Play Console › App content › Advertising ID: declare **Yes**, because the Meta SDK can read it.
  Admin decides whether it is actually collected.
- Code:
  - `lib/core/analytics/meta_events.dart`: every call is a no-op while the SDK is off, and never throws.
  - Android setup: `android/app/build.gradle.kts` and `AndroidManifest.xml`.
