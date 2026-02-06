# RentIt Frontend Testing Guide

## Frontend Status
✅ **Frontend is RUNNING** at: `http://localhost:5174/`

## Pre-Test Checklist
Ensure all backend services are running:
- ✅ API Gateway: `http://localhost:8080`
- ✅ User Service: `http://localhost:8081`
- ✅ Item Service: `http://localhost:8082`
- ✅ Booking Service: `http://localhost:8083`
- ✅ Payment Service: `http://localhost:8084`

---

## Test Scenarios

### 1. Login Flow (Owner)
**URL**: `http://localhost:5174/`

**Test Credentials**:
```
Email: rahul.sharma@gmail.com
Password: rahul@123
```

**Expected Behavior**:
- ✅ Login button shows "Logging in..." during request
- ✅ Redirects to **Owner Dashboard** after successful login
- ✅ Token saved in localStorage
- ✅ If wrong password → Error message displays

---

### 2. Login Flow (Renter)
**Test Credentials**:
```
Email: sneha.patil@gmail.com
Password: sneha@456
```

**Expected Behavior**:
- ✅ Redirects to **Renter Dashboard** after successful login
- ✅ Dashboard shows available items to rent

---

### 3. Owner Dashboard Tests
After logging in as Rahul (Owner):

#### Test 3.1: View My Items
- Navigate to **Owner Dashboard**
- Should display list of items owned by Rahul
- Items should show: Name, Price, Category, Status (Available/Booked)

#### Test 3.2: Add New Item
Click "Add Item" button:
```
Item Name: Test Laptop
Description: For testing purposes
Price Per Day: 100.0
Category: Electronics (select from dropdown)
Image URL: https://example.com/test.png
```
**Expected**: Item appears in "My Items" list immediately

#### Test 3.3: View Booking Requests
- Click "Booking Requests" tab
- Should show list of REQUESTED bookings for your items
- Each booking shows: Renter Name, Item Name, Dates, Status

#### Test 3.4: Approve a Booking
- Find a booking with status "REQUESTED"
- Click "Approve" button
- **Expected**: Status changes to "APPROVED", item marked as unavailable

---

### 4. Renter Dashboard Tests
After logging in as Sneha (Renter):

#### Test 4.1: Browse Available Items
- Dashboard shows grid/list of available items
- Each item card shows: Image, Name, Price, Category

#### Test 4.2: Book an Item
Click on an available item:
```
Start Date: 2027-03-01
End Date: 2027-03-05
```
- Click "Book Now"
- **Expected**: Booking created with status "REQUESTED"

#### Test 4.3: View My Bookings
- Click "My Bookings" tab
- Should show all bookings made by Sneha
- Shows Status: REQUESTED → APPROVED →CONFIRMED

#### Test 4.4: Make Payment
- Find an APPROVED booking
- Click "Pay Now"
- Enter amount (should auto-calculate: days * pricePerDay)
- **Expected**: Payment successful, booking → CONFIRMED

---

### 5. Registration Flow
**URL**: `http://localhost:5174/register`

**Test New User Registration**:
```
Name: Test User
Email: testuser@gmail.com
Password: test@123
Phone: 1234567890
Role: RENTER (or OWNER)
```

**Expected Behavior**:
- ✅ Success message appears
- ✅ Redirects to login page
- ✅ Can login with new credentials

---

### 6. Edge Cases to Test

#### Test 6.1: Expired Token
- Login
- Wait 1 hour (token expiry)
- Try to perform an action (e.g., load dashboard)
- **Expected**: Automatically logged out, redirected to login

#### Test 6.2: Double Booking Prevention
- Try to book an item that's already APPROVED/CONFIRMED
- **Expected**: Error message "Item not available"

#### Test 6.3: Invalid Amount Payment
- Try to pay with wrong amount for a booking
- **Expected**: Error "Incorrect payment amount"

---

## API Endpoints Called by Frontend

### Authentication
- `POST /auth/login` → Login
- `POST /users/register` → Register

### Items (Owner)
- `GET /items/owner/{ownerId}` → My Items
- `POST /items/addItem` → Create Item
- `PUT /items/{id}` → Update Item
- `DELETE /items/{id}` → Delete Item

### Items (Renter)
- `GET /items/available` → Browse Items
- `GET /items/{id}` → Item Details

### Bookings (Owner)
- `GET /bookings/owner/{ownerId}` → Booking Requests
- `PUT /bookings/{id}/approve` → Approve
- `PUT /bookings/{id}/reject` → Reject

### Bookings (Renter)
- `POST /bookings` → Create Booking
- `GET /bookings/renter/{renterId}` → My Bookings

### Payments
- `POST /payments` → Make Payment

---

## Common Issues & Solutions

### Issue 1: CORS Error
**Symptom**: Console shows "CORS policy blocked"
**Solution**: Ensure API Gateway has CORS enabled for `http://localhost:5174`

### Issue 2: 401 Unauthorized
**Symptom**: All requests fail with 401
**Solution**: 
- Check if token is in localStorage
- Verify token hasn't expired
- Re-login

### Issue 3: Items Not Loading
**Symptom**: Dashboard empty even though data exists
**Solution**: 
- Check browser console for errors
- Verify backend service is running
- Check Network tab for API call status

---

## Browser Console Testing Commands

Open DevTools (F12) and run:

```javascript
// Check if token exists
localStorage.getItem('token')

// Check current user role
localStorage.getItem('role')

// Clear session (logout)
localStorage.clear()
```

---

## Success Criteria
A fully functional frontend should allow:
1. ✅ Owner can CRUD items
2. ✅ Owner can approve/reject bookings
3. ✅ Renter can browse and book items
4. ✅ Renter can make payments
5. ✅ Proper error handling everywhere
6. ✅ Responsive UI on mobile/tablet

---

## Next Steps After Testing
1. Test all user flows manually
2. Fix any bugs found
3. Add loading skeletons for better UX
4. Implement search/filter functionality
5. Add confirmation dialogs for delete actions
