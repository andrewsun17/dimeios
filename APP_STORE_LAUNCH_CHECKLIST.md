# Dime App Store Launch Checklist

This checklist separates **code-complete** tasks from **manual/external** tasks required to ship.

## 1) In-app code/status (completed in repo)

- [x] Live Google Places integration (no runtime mock fallback in production flow)
- [x] Live Google Weather integration using selected location/date/time
- [x] Calendar event creation via EventKit
- [x] Calendar usage strings configured in build settings:
  - `NSCalendarsFullAccessUsageDescription`
  - `NSCalendarsUsageDescription`
- [x] Location usage string configured:
  - `NSLocationWhenInUseUsageDescription`
- [x] App display name set to `dime`
- [x] Saved plans persist and render useful card summaries
- [x] Share flow customized (Messages / Copy for Notes with links)

## 2) Required external setup (must be done outside Xcode)

### Google Cloud / Maps Platform

- [ ] Enable billing for the project
- [ ] Enable APIs used by app:
  - [ ] Places API (New)
  - [ ] Weather API
- [ ] Restrict API keys:
  - [ ] iOS app restriction (bundle ID)
  - [ ] API restrictions (only required APIs)
  - [ ] Quota limits + alerts
- [ ] Create separate prod/staging keys

### App Store Connect

- [ ] Fill App Privacy (nutrition labels) accurately
- [ ] Add support URL (live)
- [ ] Add marketing website URL (live)
- [ ] Verify privacy policy URL is live and owned by you (`https://dimeapp.co/privacy`)
- [ ] Set category, age rating, and content declarations
- [ ] Prepare screenshots for required device classes
- [ ] Add App Review notes (explain API-backed itinerary generation)

## 3) Security hardening before wide release

- [ ] Move API calls behind backend proxy/token service (recommended)
- [ ] Rotate current keys before production launch
- [ ] Keep no long-lived privileged keys in client binary

## 4) QA gates before submission

- [ ] Test on physical devices (not only simulator)
- [ ] Verify behavior for:
  - [ ] Offline / no internet
  - [ ] Slow network
  - [ ] API 4xx/5xx failures
  - [ ] Permission denied (location/calendar)
  - [ ] Missing photo / missing weather
- [ ] Confirm no critical clipping on smaller screens
- [ ] Confirm tab persistence and saved-plan navigation flow
- [ ] Confirm share flows on real device

## 5) Release steps

- [ ] Increment build/version
- [ ] Archive in Release config
- [ ] Validate and upload build
- [ ] TestFlight smoke pass
- [ ] Submit for App Review

