# Barangay Management System

React + Vite Barangay Information System v1.0 with Firebase authentication and a LocalStorage-first data layer.

## Run

1. Install Node.js LTS.
2. Run `npm install`.
3. Copy `.env.example` to `.env` if Firebase services are enabled.
4. Run `npm run dev`.

## Firebase Console

Enable Authentication providers:
- Email/Password
- Google

Create Firestore Database and Storage.

Publish `firestore.rules` and `storage.rules` using Firebase CLI or paste them into Firebase Console.

## Important role setup

New Google users are created as `resident` by default. To create an administrator/staff/official account, an administrator should set the role in the user's Firestore document. Do not allow ordinary users to elevate their own role.

Recommended roles:
- admin
- staff
- official
- resident

## BIS v1 features

- Dashboard statistics and responsive population-by-purok analytics.
- Resident digital profiles with generated `BIS-YYYY-XXXX` IDs, search, filtering and CSV export.
- Household grouping by address and purok.
- Five certificate types with fee/status tracking, official print format and browser PDF printing.
- Blotter/incident reporting with mediation status fields.
- Officials management, reports and revenue tracking.
- Barangay settings with Data Privacy Act notice and JSON backup/restore.

The browser data layer stores records in LocalStorage under `barangayconnect_bis_v1`, so the workflows can be tested without Firebase or a server. Firebase authentication remains available for protected deployments.

## Collections

users, residents, households, certificateRequests, clearanceRequests, blotterReports, ordinances, resolutions, assets, notifications, activityLogs

## Database

The production MySQL design is in [database/schema.sql](database/schema.sql). It includes residents, households, certificates, blotter reports, officials, revenue, users, settings, activity logs and notifications.
