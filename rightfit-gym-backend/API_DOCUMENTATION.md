# RightFit Gym - Postman API Documentation

**Base URL**: `http://localhost:8082`

---

## 1. Authentication (Public)
These endpoints do not require a token.

| Feature | Method | Endpoint | Request Body (JSON) |
| :--- | :--- | :--- | :--- |
| **Login** | `POST` | `/api/auth/login` | `{"mobile": "9999999999", "password": "admin123"}` |
| **Register** | `POST` | `/api/auth/register` | `{"fullName": "John Doe", "mobile": "9876543210", "email": "john@example.com", "password": "password123", "role": "CUSTOMER"}` |
| **Forgot Password** | `POST` | `/api/auth/forgot-password` | `{"email": "user@example.com"}` |
| **Reset Password** | `POST` | `/api/auth/reset-password` | `{"email": "user@example.com", "otp": "123456", "newPassword": "newPassword123"}` |

---

## 2. AI Features (Auth Required)
*Header: `Authorization: Bearer <token>`*

| Feature | Method | Endpoint | Request Body (JSON) | Description |
| :--- | :--- | :--- | :--- | :--- |
| **AI Chat** | `POST` | `/api/chat` | `{"message": "How do I lose weight?"}` | General fitness guidance. |
| **Progress Predict** | `POST` | `/api/ai/progress/predict` | `{}` | Predicts 30-day fitness outcome. |
| **Injury Risk** | `POST` | `/api/ai/injury-risk` | `{}` | Assesses risk based on intensity. |

---

## 3. Customer Dashboard & Profile (Auth Required)
*Header: `Authorization: Bearer <token>`*

| Feature | Method | Endpoint | Description |
| :--- | :--- | :--- | :--- |
| **Get Dashboard** | `GET` | `/api/customer/dashboard` | Summary of attendance, reminders. |
| **Get Profile** | `GET` | `/api/customer/profile` | View your membership and measurements. |
| **Update Profile** | `PUT` | `/api/customer/profile` | Update info (Weight, Injury history, etc). |

---

## 4. Workout & Diet (Public GET)

| Feature | Method | Endpoint | Description |
| :--- | :--- | :--- | :--- |
| **List Workouts** | `GET` | `/api/workouts` | Get all training plans. |
| **Workout Details**| `GET` | `/api/workouts/{id}` | Get specific exercises for a day. |
| **List Diet Plans** | `GET` | `/api/diet` | Get all nutrition plans. |
| **Diet Details** | `GET` | `/api/diet/{id}` | Get specific meals for a day. |

---

## 5. Admin Panel (Admin Auth Required)
*Header: `Authorization: Bearer <admin_token>`*

| Feature | Method | Endpoint | Description |
| :--- | :--- | :--- | :--- |
| **Admin Stats** | `GET` | `/api/admin/dashboard` | Global stats for the gym. |
| **List Members** | `GET` | `/api/admin/members` | View all registered members. |
| **Manage Reports** | `GET` | `/api/admin/reports` | Business and enrollment reports. |
| **Delete Member** | `DELETE`| `/api/admin/members/{id}` | Remove a member account. |

---

## Postman Configuration
1. **Headers**: Set `Content-Type: application/json`.
2. **Authorization**: Use `Bearer Token` and paste the token from the login response.
3. **Health Check**: `GET http://localhost:8082/api/health` should return "OK".
