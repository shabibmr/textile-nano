# Review mode

A reviewer long-presses any part of the app and writes a comment about it.
Builds without `REVIEW_MODE` show nothing.

## One-time setup

Comments are stored in the `review_comments` collection of the project's
`(default)` Firestore database (project `algotailor`).

In the Firebase console, open Firestore, then **Rules**. Add this block inside
the existing `match /databases/{database}/documents { ... }`. Keep the rules
that are already there.

    match /review_comments/{id} {
      allow read, create: if true;
      allow update: if request.resource.data.diff(resource.data)
          .affectedKeys().hasOnly(['done']);
    }

The app does not use Firebase Auth, so this lets anyone with the app's Firebase
config read and add comments, including the screenshots. Remove the block when
the review is over.

## Run

    flutter run -d chrome --dart-define=REVIEW_MODE=true

Add the same `--dart-define` to `flutter build` for a build you hand to a reviewer.

## Use

- **Review** turns review mode on. The app then ignores taps and scrolling.
- Long-press a widget, write the comment, **Save**.
- **Stop review** to navigate again. Drag the button if it is in the way.
- **Comments** lists the newest 100, marks them done, and copies them as Markdown.

Screenshots can contain customer data. Use test data for reviews.
