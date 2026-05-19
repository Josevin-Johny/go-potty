# Go Potty Childcare Assignment

A Flutter web app for childcare organisations to manage children. Supports multiple organisations, role-based access (viewer/editor), and real-time data using Firebase Auth and Firestore emulators.

## Setup

**Requirements:** Node 20, Java, Flutter, Firebase CLI

```bash
npm install -g firebase-tools
firebase login
```

## Running

**Start emulators:**
```bash
cd backend/functions && npm run serve
```

**Create a test user:**
```bash
npm run script:create_user <email> <password> <orgId> <role>

# Examples
npm run script:create_user editor@example.com pass123 org-1 editor
npm run script:create_user viewer@example.com pass123 org-1 viewer
```

**Run Flutter app:**
```bash
cd frontend/childcare_app && flutter run -d chrome
```

Emulator UI: http://127.0.0.1:4000

## Running Tests

```bash
cd backend/functions && npm test
```

## Architecture

**Roles** are stored as Firebase custom claims (`orgId`, `role`) on the JWT token — not in Firestore. Security rules check `request.auth.token.role` directly, requiring no additional reads.

**Data model:**
```
/organisations/{orgId}/children/{childId}
  - name, dateOfBirth, dateJoined
  - createdAt, createdBy  (immutable — enforced in rules)
```

**Role system** uses a plain string — new roles can be added without schema changes.

**State management** uses Flutter's `StreamBuilder` against Firestore real-time streams. BLoC would be the natural next step for a larger feature set.
