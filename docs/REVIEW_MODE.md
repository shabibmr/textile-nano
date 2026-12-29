# Review mode

A reviewer long-presses any part of the app and writes a comment about it.
Builds without `REVIEW_MODE` show nothing.

## One-time setup

1. Create the database (project `algotailor`), choosing your region:

       firebase firestore:databases:create review-comments --location=<region> --project algotailor

2. In the Firebase console, open Firestore, select `review-comments`, and set
   these rules on **that database only**:

       rules_version = '2';
       service cloud.firestore {
         match /databases/{database}/documents {
           match /comments/{id} {
             allow read, create: if true;
             allow update: if request.resource.data.diff(resource.data)
                 .affectedKeys().hasOnly(['done']);
           }
         }
       }

   The app does not use Firebase Auth, so these rules let anyone with the app's
   Firebase config read and add comments, including the screenshots. Close the
   rules (`if false`) when the review is over.

## Run

    flutter run -d chrome --dart-define=REVIEW_MODE=true

Add the same `--dart-define` to `flutter build` for a build you hand to a reviewer.

## Use

- **Review** turns review mode on. The app then ignores taps and scrolling.
- Long-press a widget, write the comment, **Save**.
- **Stop review** to navigate again. Drag the button if it is in the way.
- **Comments** lists the newest 100, marks them done, and copies them as Markdown.

Screenshots can contain customer data. Use test data for reviews.
