# RightFit Gym Backend - Fixed

## Main fixes
- Standardized every Java package to `com.rightfit.rightfit_gym`.
- Corrected all mismatched imports that referenced `rightfit_gym_backend`.
- Fixed `NotificationService` User type/import errors.
- Added notification read, read-all and delete service methods.
- Added repository query for unread notifications.
- Kept notification controller endpoints aligned with the Flutter app.
- Added explicit MySQL driver and dialect configuration.
- Added environment-variable overrides for database and JWT settings.

## Run
1. Start MySQL.
2. Set your MySQL password if it is not `root`:
   - PowerShell: `$env:DB_PASSWORD="your_password"`
3. From this folder run:
   - `mvn clean spring-boot:run`
4. Test: `http://localhost:8082/api/health`

## Notification endpoints
- `GET /api/notifications/my`
- `GET /api/notifications/all`
- `POST /api/notifications/send/{userId}`
- `PUT /api/notifications/read/{id}`
- `PUT /api/notifications/read-all`
- `DELETE /api/notifications/{id}`
