# RightFit Gym Backend - Complete Runnable Logic

## Included Modules
- Auth Register/Login with JWT
- Customer Profile and Dashboard
- Membership Plans and Buy Plan
- Workout Plans and Exercises
- Diet Plans and Meals
- Attendance Check-in
- Progress Tracking
- Payments
- Notifications
- Admin Dashboard and Members
- Data Seeder with sample data

## Run Steps
1. Create MySQL database:
```sql
CREATE DATABASE rightfit_gym;
```

2. Open `src/main/resources/application.properties`
Set your MySQL password:
```properties
spring.datasource.username=root
spring.datasource.password=
```
If your password is root:
```properties
spring.datasource.password=root
```

3. Run:
```bash
mvn spring-boot:run
```
If Maven is not installed, run from IntelliJ or use Maven wrapper if available.

Backend URL:
```text
http://localhost:8082
```

## Postman API Documentation
A detailed list of all endpoints, request bodies, and auth requirements is available in [API_DOCUMENTATION.md](./API_DOCUMENTATION.md).

### Quick Test Links
- **Health**: `GET http://localhost:8082/api/health`
- **Login**: `POST http://localhost:8082/api/auth/login`

### Default Admin
mobile: 9999999999
password: admin123
