RightFit Gym Flutter Backend Connected Fix

Backend must run:
http://localhost:8082

Android emulator uses:
http://10.0.2.2:8082

Fixed:
1. Login now checks role from backend.
2. ADMIN opens AdminDashboardScreen.
3. CUSTOMER opens CustomerShell.
4. Admin sidebar buttons now open Reports, Support, Settings, Logout.
5. Admin quick login button added on login screen for testing.

Admin test login:
Mobile: 9999999999
Password: admin123

Run:
cd rightfit_gym_app_new
flutter clean
flutter pub get
flutter run
