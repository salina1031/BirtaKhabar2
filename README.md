BirtaKhabar

Real-time Local News & Emergency Alert App for Birtamode, Jhapa, Nepal

BirtaKhabar is a Flutter + Firebase mobile/web application that gives residents of Birtamode one reliable place for verified local news, emergency alerts, community tips, and a local business directory. It was built as a final-year Bachelor of Information Technology (Hons) project at Balmiki Lincoln College / Lincoln University College.



Problem

Local information in Birtamode is scattered across Facebook pages, WhatsApp groups, and word of mouth. When floods, fires, or road blocks happen, updates are often late or unverified. National media rarely covers town-level detail. Local businesses also lack an affordable digital channel.

Solution

A single cross-platform app where:







Role



What they can do





Resident



Read categorised news, get emergency alerts, like/comment/share, submit tips with photos, browse businesses, manage profile & notifications, optional Premium (mock, ad-free)





Admin



Moderate tips, publish news, broadcast alerts, manage business listings

All content is stored in Firebase (not hardcoded in the app). Real-time updates use Firestore streams.



Features





Email/password authentication with role-based access (user / admin)



Real-time news feed with category filters



Emergency alerts with severity levels + local notifications (Android)



Community tips (photo upload → admin approve/reject)



Business directory with featured listings and one-tap call



Likes, comments, share



Mock Premium — hides in-feed ads (no real payment)



Forgot password via Firebase Auth email link



Responsive layout for phone and web



Same codebase for Android and Web



Tech stack







Layer



Technology





Frontend



Flutter (Dart), Material 3, Provider





Backend



Firebase Auth, Cloud Firestore, Firebase Storage





Notifications



flutter_local_notifications





Other



image_picker, cached_network_image, share_plus, url_launcher



Project structure

lib/
  main.dart                 # App entry, theme
  firebase_options.dart     # From flutterfire configure
  models/                   # User, Article, Alert, Tip, Business
  providers/                # AuthProvider, NewsProvider
  services/                 # NotificationService
  screens/                  # Login, resident tabs, admin dashboard
  widgets/                  # Category chips, alert banner, premium banner
  utils/                    # Responsive helpers
firestore.rules             # Security rules
seed.js                     # Optional: seed sample news into Firestore



Setup (from zero)

1. Prerequisites





Flutter SDK ≥ 3.3



Node.js (only if you use seed.js)



A Firebase project

2. Clone / open the project

cd BirtaKhabar
flutter pub get

3. Firebase project





Create a project at console.firebase.google.com



Enable Authentication → Email/Password



Create Firestore database



Enable Storage

4. Connect Flutter to Firebase

dart pub global activate flutterfire_cli
firebase login
flutterfire configure

Select platforms Android and Web. When asked for the Android package name, use e.g. com.example.birtakhabar (do not leave it empty).

If platform folders are missing:

flutter create . --project-name birtakhabar --platforms=android,web,windows

5. Security rules

Deploy the included rules:

firebase init firestore   # if firebase.json is missing
firebase deploy --only firestore:rules

Or paste firestore.rules into Firestore → Rules → Publish in the console.

6. Create an admin user





Register normally in the app



Firebase Console → Firestore → users → open your document



Set field role = "admin" (exact lowercase string)



Log out and log in again

7. Run

flutter run -d chrome    # web
flutter run              # Android device/emulator



Seeding sample data (optional)

Sample Nepal / Birtamode news is not in the Flutter code. Use seed.js to write it to Firestore once.

npm install firebase-admin





Firebase Console → Project settings → Service accounts → Generate new private key



Save as serviceAccountKey.json next to seed.js



Run:

node seed.js

This adds articles (including Bhote Koshi flood updates), alerts, and businesses. Re-running adds more documents; it does not delete old ones.



How to use the app

Residents





Register / log in



Home — live feed, category chips, optional Premium banner



Alerts — emergency notices



Business — directory + Call



Profile — name, notification toggles, mock Premium switch



Submit Tip (FAB on Home) — text + optional photo for admin review

Forgot password: on the login screen, enter email → reset link is sent by Firebase.

Premium (mock): hides sponsored cards in the feed. No real payment — academic demo only.

Admins

After login you land on the Admin Dashboard:







Tab



Purpose





Approve Tips



Accept (publishes as article) or reject community tips





Publish News



Create categorised articles





Broadcast Alerts



Create/close severity-based alerts





Manage Businesses



Add/delete listings, featured flag



Firestore collections







Collection



Purpose





users



Profile, role, isPremium, notification prefs





articles



Published news (+ reactions / comments subcollections)





alerts



Emergency alerts (isActive, severity)





newsTips



Community tips (status: pending / approved / rejected)





businesses



Local directory



Security (summary)





Reads require sign-in



Only admins can create/delete articles, alerts, businesses



Tips: any signed-in user can create; only admin can approve/reject



Users can update their own profile; admins can update any

If writes fail with permission-denied, confirm:





Rules are published



Your user document has role: "admin"



You logged out and back in after changing the role



Team







Members



Supervisor





Shristi Kharel, Prakriti Pathak, Naina Mishra, Nikesh Mishra, Riya Karki, Salina Bhattarai, Sagar Karki



Darpan Subedi

Institution: Balmiki Lincoln College — Faculty of Computer Science and Multimedia, Lincoln University College, Malaysia

Report date: June 2026



Out of scope (MVP)





Production iOS App Store release



Live payment gateways (eSewa / Khalti) — Premium is mocked



Direct link to national disaster systems



AI content moderation



Full multi-municipality expansion



License / academic use

Submitted in partial fulfilment of the requirements for the degree of Bachelor of Information Technology (Hons).
Reuse for learning and similar hyperlocal projects is welcome with attribution.