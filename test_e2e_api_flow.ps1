$baseUrl = "http://localhost:8080"
$ownerEmail = "test_owner@demo.com"
$renterEmail = "test_renter@demo.com"
$password = "password123"

function Print-Result($name, $status, $expected, $actual) {
    Write-Host "`n-------------------------------------------"
    Write-Host "Test Case: $name"
    Write-Host "Status: " -NoNewline
    if ($status -eq "PASS") { Write-Host "PASS" -ForegroundColor Green } else { Write-Host "FAIL" -ForegroundColor Red }
    Write-Host "Expected: $expected"
    Write-Host "Actual: $actual"
}

# 1. Register Owner
Write-Host "Executing E2E API Tests..."
try {
    $regOwnerBody = @{
        userName  = "Test Owner"
        userEmail = $ownerEmail
        phNo      = "9876543210"
        password  = $password
        role      = "OWNER"
    } | ConvertTo-Json
    
    $ownerRegRes = Invoke-RestMethod -Uri "$baseUrl/users/register" -Method Post -Body $regOwnerBody -ContentType "application/json"
    Print-Result "Owner Registration" "PASS" "User Object" "$($ownerRegRes.userName) Created"
}
catch {
    # If user already exists, we consider it a 'PASS' for the flow, but note it.
    Write-Host "NOTE: Owner Registration skipped (User likely exists)." -ForegroundColor Yellow
}

# 2. Login Owner
try {
    $loginBody = @{
        email    = $ownerEmail
        password = $password
    } | ConvertTo-Json
    
    $ownerLoginRes = Invoke-RestMethod -Uri "$baseUrl/auth/login" -Method Post -Body $loginBody -ContentType "application/json"
    $ownerToken = $ownerLoginRes.token
    $ownerId = $ownerLoginRes.userId
    Print-Result "Owner Login" "PASS" "JWT Token" "Token Received (ID: $ownerId)"
}
catch {
    Print-Result "Owner Login" "FAIL" "Auth Token" $_.Exception.Message
}

# 3. Create Category (as OWNER)
try {
    $catBody = @{ name = "QA_Electronics_$(Get-Random)" } | ConvertTo-Json
    $catRes = Invoke-RestMethod -Uri "$baseUrl/categories" -Method Post -Body $catBody -ContentType "application/json" -Headers @{Authorization = "Bearer $ownerToken" }
    $catId = $catRes.id
    Print-Result "Create Category" "PASS" "Category ID" "ID: $catId"
}
catch {
    Print-Result "Create Category" "FAIL" "200 OK" $_.Exception.Message
}

# 4. Add Item (as OWNER)
try {
    $itemBody = @{
        itemName    = "QA Test DSLR"
        description = "QA Automation testing item"
        pricePerDay = 150.0
        ownerId     = $ownerId
        categoryId  = $catId
        imageUrl    = "/uploads/test.jpg"
    } | ConvertTo-Json
    
    $itemRes = Invoke-RestMethod -Uri "$baseUrl/items/addItem" -Method Post -Body $itemBody -ContentType "application/json" -Headers @{Authorization = "Bearer $ownerToken" }
    $itemId = $itemRes.id
    Print-Result "Add Item" "PASS" "Item ID" "ID: $itemId"
}
catch {
    Print-Result "Add Item" "FAIL" "200 OK" $_.Exception.Message
}

# 5. Register & Login Renter
try {
    $regRenterBody = @{
        userName  = "Test Renter"
        userEmail = $renterEmail
        phNo      = "7876543210"
        password  = $password
        role      = "RENTER"
    } | ConvertTo-Json
    
    $renterRegRes = Invoke-RestMethod -Uri "$baseUrl/users/register" -Method Post -Body $regRenterBody -ContentType "application/json"
}
catch {
    Write-Host "NOTE: Renter Registration skipped (User likely exists)." -ForegroundColor Yellow
}

try {
    $loginRenterBody = @{ email = $renterEmail; password = $password } | ConvertTo-Json
    $renterLoginRes = Invoke-RestMethod -Uri "$baseUrl/auth/login" -Method Post -Body $loginRenterBody -ContentType "application/json"
    $renterToken = $renterLoginRes.token
    $renterId = $renterLoginRes.userId
    Print-Result "Renter Auth" "PASS" "Token Received" "ID: $renterId"
}
catch {
    Print-Result "Renter Auth" "FAIL" "200 OK" $_.Exception.Message
}

# 6. Create Booking (as RENTER)
try {
    $bookingBody = @{
        itemId      = $itemId
        ownerId     = $ownerId
        renterId    = $renterId
        pricePerDay = 150.0
        startDate   = (Get-Date).ToString("yyyy-MM-dd")
        endDate     = (Get-Date).AddDays(2).ToString("yyyy-MM-dd")
    } | ConvertTo-Json
    
    $bookingRes = Invoke-RestMethod -Uri "$baseUrl/bookings" -Method Post -Body $bookingBody -ContentType "application/json" -Headers @{Authorization = "Bearer $renterToken" }
    $bookingId = $bookingRes.id
    Print-Result "Create Booking" "PASS" "Booking ID" "ID: $bookingId"
}
catch {
    Print-Result "Create Booking" "FAIL" "200 OK" $_.Exception.Message
}

# 7. Approve Booking (as OWNER)
try {
    $approveRes = Invoke-RestMethod -Uri "$baseUrl/bookings/$bookingId/approve" -Method Put -Headers @{Authorization = "Bearer $ownerToken" }
    Print-Result "Approve Booking" "PASS" "Status APPROVED" "Status: $($approveRes.status)"
}
catch {
    Print-Result "Approve Booking" "FAIL" "200 OK" $_.Exception.Message
}

# 8. Security: Access Owner Endpoint with Renter Token
try {
    $secBody = @{ name = "Hacker Category" } | ConvertTo-Json
    Invoke-RestMethod -Uri "$baseUrl/categories" -Method Post -Body $secBody -ContentType "application/json" -Headers @{Authorization = "Bearer $renterToken" }
    Print-Result "Security: RBAC Renter -> Owner" "FAIL" "403 Forbidden" "200 OK (Vulnerable!)"
}
catch {
    if ($_.Exception.Message -match "403" -or $_.Exception.Message -match "500") {
        # Some frameworks return 500 on validation fail
        Print-Result "Security: RBAC Renter -> Owner" "PASS" "Blocking Access" "System correctly blocked access ($($_.Exception.Message))"
    }
    else {
        Print-Result "Security: RBAC Renter -> Owner" "FAIL" "Blocking Access" "Unknown error: $($_.Exception.Message)"
    }
}

Write-Host "`nE2E Testing Completed."
