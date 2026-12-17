# Abhi Arya Photography Studio

A SwiftUI iOS app for browsing photography services, viewing studio information, and submitting appointment requests.

## Booking API

The Node.js API accepts booking requests and stores them in SQLite. It requires Node.js 22.13 or later and has no third-party package dependencies.

```sh
npm start
npm test
```

By default, the API listens on `127.0.0.1:3000` and stores requests in `data/bookings.sqlite`. Set `PORT`, `HOST`, or `DB_PATH` to change those defaults. Keep the service on localhost unless you have configured a secure deployment; the API does not include authentication.

For Render, `render.yaml` configures the API and a persistent 1 GB disk for SQLite. Deploy the repository as a Blueprint in your Render account; Render's persistent disk requires a paid service plan.

Submit a `POST /api/bookings` request with `Content-Type: application/json` and a JSON body:

```json
{
  "customerName": "Alex Example",
  "email": "alex@example.com",
  "service": "Family Photography",
  "appointmentDate": "2030-01-15",
  "appointmentTime": "10:00 AM",
  "notes": "Family portraits"
}
```

Accepted bookings are requests only, not confirmed appointments. The API returns `201` with the request ID.

## Build and run

Open `Abhi-Arya-Photography-Studio.xcodeproj` in Xcode, select the **Abhi Arya Photography Studio** scheme, then run on an iOS 17 or later simulator/device.

## Tests

The booking form validation tests cover empty and whitespace-only names, malformed email addresses, and valid values. Run them with the **AbhiAryaPhotographyTests** scheme action in Xcode.

GitHub Actions runs the API tests and iOS build/test suite on a macOS runner for pushes to `main`, pull requests, and manual runs.
