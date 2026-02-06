# RentIt API Sample Data (Customized)
**Base URL**: `http://localhost:8080`

Based on your actual database validation:

---

## 1. User & Auth
Use **Rahul Sharma (Owner)** or **Sneha Patil (Renter)** for realistic tests.

**Login (Owner)**
* **POST** `/auth/login`
```json
{
  "email": "rahul.sharma@gmail.com",
  "password": "rahul@123"
}
```
*(Copy the token from response)*

**Login (Renter)**
* **POST** `/auth/login`
```json
{
  "email": "sneha.patil@gmail.com",
  "password": "sneha@456"
}
```

---

## 2. Item Service
*Headers: `Authorization: Bearer <OWNER_TOKEN>`*

**Add New Category**
* **POST** `/categories`
```json
{
  "name": "Gardening"
}
```

**Add New Item (for Rahul - ID 1)**
* **POST** `/items/addItem`
```json
{
  "itemName": "Hedge Trimmer",
  "description": "Electric hedge trimmer",
  "pricePerDay": 200.0,
  "categoryId": 3,
  "ownerId": 1,
  "imageUrl": "https://example.com/trimmer.png"
}
```
*(Uses Category ID 3 'Tools')*

**Get Available Items**
* **GET** `/items/available`
*Should list "Power Drill Machine" (ID 4) and "DSLR Tripod" (ID 5) as they have `1` (true) in `available` column.*

---

## 3. Booking Service
*Headers: `Authorization: Bearer <RENTER_TOKEN>`*

**Book an Available Item**
* **POST** `/bookings`
*Target: Power Drill Machine (ID 4), currently available.*
```json
{
  "itemId": 4,
  "renterId": 2,
  "ownerId": 1,
  "startDate": "2026-03-01",
  "endDate": "2026-03-03"
}
```
*Response will give you a new **Booking ID** (e.g., 10).*

**Approve Booking (Switch to OWNER_TOKEN)**
* **PUT** `/bookings/10/approve`
*(Replace `10` with the actual booking ID from the previous step)*

---

## 4. Payment Service
*Headers: `Authorization: Bearer <RENTER_TOKEN>`*

**Pay for Approved Booking**
* **POST** `/payments`
```json
{
  "bookingId": 10,
  "paymentMethod": "UPI",
  "amount": 500.0,
  "status": "SUCCESS"
}
```
*(Amount = 2 days * 250 price/day)*

---


---

## 5. Utility / Query Endpoints

### User Service
*   **Get User Details**: `GET /users/{userId}` (e.g., `/users/1`)

### Item Service
**Get Single Item (e.g., Power Drill)**
* **GET** `/items/4`

**Get Items by Owner (Rahul - ID 1)**
* **Header**: `Authorization: Bearer <OWNER_TOKEN>`
* **GET** `/items/owner/1`

**Get Items by Category (Tools - ID 3)**
* **GET** `/items/category/3`

### Booking Service
*Headers: `Authorization: Bearer <TOKEN>`*

**Get My Bookings (Renter - Sneha ID 2)**
* **GET** `/bookings/renter/2`
*Shows history of what Sneha has rented.*

**Get Booking Requests (Owner - Rahul ID 1)**
* **GET** `/bookings/owner/1`

---

## 6. Maintenance & Management Endpoints

### Item Service
*Headers: `Authorization: Bearer <OWNER_TOKEN>`*

**Update Item (Rahul - ID 1)**
* **PUT** `http://localhost:8080/items/4`
* *Scenario: Use this to change the price or description of the Power Drill.*
```json
{
  "itemName": "Power Drill Machine Pro",
  "description": "Updated description with extra bits",
  "pricePerDay": 275.0,
  "categoryId": 3,
  "ownerId": 1,
  "imageUrl": "https://example.com/drill-updated.png"
}
```


**Delete Item (Rahul - ID 1)**
* **DELETE** `http://localhost:8080/items/4`
* *Scenario: Delete an item completely. Fails if item doesn't exist. Be careful if bookings depend on it!*

### Booking Service
*Headers: `Authorization: Bearer <OWNER_TOKEN>`*

**Reject Booking Request**
* **PUT** `http://localhost:8080/bookings/11/reject`

---

## 7. Internal / Manual Overrides (Optional)

### Item Service
*Headers: `Authorization: Bearer <OWNER_TOKEN>`*

**Manually Mark Item as Booked**
* **PUT** `http://localhost:8080/items/4/book`
* *Scenario: Force mark an item as unavailable without going through booking process.*

**Manually Mark Item as Available**
* **PUT** `http://localhost:8080/items/4/available`
* *Scenario: Reset an item to available status manually.*
