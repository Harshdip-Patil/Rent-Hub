# ===============================================================================
# RentIt Complete API Test Suite
# ===============================================================================
# This script tests all API endpoints and user flows in the RentIt application.
# Run with: .\test_complete_api.ps1
# ===============================================================================

$ErrorActionPreference = "Continue"

# ===== CONFIGURATION =====
$baseUrl = "http://localhost:8080"
$testResults = @()
$totalTests = 0
$passedTests = 0
$failedTests = 0

# ===== TEST CREDENTIALS =====
$ownerEmail = "rahul.sharma@gmail.com"
$ownerPassword = "rahul@123"
$renterEmail = "sneha.patil@gmail.com"
$renterPassword = "sneha@456"

# ===== HELPER FUNCTIONS =====
function Write-TestHeader {
    param([string]$Title)
    Write-Host "`n" -NoNewline
    Write-Host ("=" * 70) -ForegroundColor Cyan
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Host ("=" * 70) -ForegroundColor Cyan
}

function Write-TestCase {
    param([string]$TestId, [string]$Description)
    Write-Host "`n[$TestId] $Description" -ForegroundColor Yellow
}

function Write-Step {
    param([string]$Step)
    Write-Host "    -> $Step" -ForegroundColor Gray
}

function Record-Result {
    param(
        [string]$TestId,
        [string]$TestName,
        [bool]$Passed,
        [string]$Details = ""
    )
    
    $script:totalTests++
    if ($Passed) {
        $script:passedTests++
        Write-Host "    [PASS] " -ForegroundColor Green -NoNewline
        Write-Host $TestName
    }
    else {
        $script:failedTests++
        Write-Host "    [FAIL] " -ForegroundColor Red -NoNewline
        Write-Host "$TestName - $Details"
    }
    
    $script:testResults += [PSCustomObject]@{
        TestId   = $TestId
        TestName = $TestName
        Status   = if ($Passed) { "PASS" } else { "FAIL" }
        Details  = $Details
    }
}

function Request-API {
    param (
        [string]$Method,
        [string]$Url,
        [hashtable]$Headers = @{},
        [object]$Body = $null,
        [bool]$ExpectError = $false
    )
    
    try {
        $params = @{
            Method          = $Method
            Uri             = $Url
            Headers         = $Headers
            ContentType     = "application/json"
            UseBasicParsing = $true
        }
        
        if ($Body) {
            $params.Body = ($Body | ConvertTo-Json -Depth 10)
        }
        
        $response = Invoke-WebRequest @params
        
        $result = @{
            Success    = $true
            StatusCode = $response.StatusCode
            Content    = $null
            Error      = $null
        }
        
        if ($response.Content) {
            try {
                $result.Content = ($response.Content | ConvertFrom-Json)
            }
            catch {
                $result.Content = $response.Content
            }
        }
        
        return $result
    }
    catch {
        $errorMessage = $_.Exception.Message
        try {
            $stream = $_.Exception.Response.GetResponseStream()
            $reader = New-Object System.IO.StreamReader($stream)
            $errorBody = $reader.ReadToEnd()
        }
        catch {
            $errorBody = ""
        }
        
        return @{
            Success    = $false
            StatusCode = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
            Content    = $null
            Error      = "$errorMessage | $errorBody"
        }
    }
}

# ===============================================================================
# START TESTING
# ===============================================================================

Write-Host @"

██████╗ ███████╗███╗   ██╗████████╗██╗████████╗
██╔══██╗██╔════╝████╗  ██║╚══██╔══╝██║╚══██╔══╝
██████╔╝█████╗  ██╔██╗ ██║   ██║   ██║   ██║   
██╔══██╗██╔══╝  ██║╚██╗██║   ██║   ██║   ██║   
██║  ██║███████╗██║ ╚████║   ██║   ██║   ██║   
╚═╝  ╚═╝╚══════╝╚═╝  ╚═══╝   ╚═╝   ╚═╝   ╚═╝   
                                                
    API Test Suite v1.0 - Complete Automated Tests
    Timestamp: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

"@ -ForegroundColor Magenta

# ===============================================================================
# TEST SECTION 1: SERVICE HEALTH CHECKS
# ===============================================================================
Write-TestHeader "SECTION 1: SERVICE HEALTH CHECKS"

Write-TestCase "TC-1.1" "API Gateway Health Check"
Write-Step "Checking if API Gateway is reachable at $baseUrl"
$response = Request-API -Method "GET" -Url "$baseUrl/items/available" -ExpectError $true
if ($response.StatusCode -ne 0) {
    Record-Result -TestId "TC-1.1" -TestName "API Gateway Reachable" -Passed $true
}
else {
    Record-Result -TestId "TC-1.1" -TestName "API Gateway Reachable" -Passed $false -Details "Gateway not responding"
}

# ===============================================================================
# TEST SECTION 2: AUTHENTICATION TESTS
# ===============================================================================
Write-TestHeader "SECTION 2: AUTHENTICATION TESTS"

# TC-2.1: Owner Login - Valid Credentials
Write-TestCase "TC-2.1" "Owner Login with Valid Credentials"
Write-Step "POST /auth/login with owner credentials"
$ownerCreds = @{ email = $ownerEmail; password = $ownerPassword }
$response = Request-API -Method "POST" -Url "$baseUrl/auth/login" -Body $ownerCreds

if ($response.Success -and $response.Content.token) {
    $ownerToken = $response.Content.token
    $ownerId = $response.Content.userId
    Record-Result -TestId "TC-2.1" -TestName "Owner Login Success" -Passed $true
    Write-Step "Token received, Owner ID: $ownerId"
}
else {
    Record-Result -TestId "TC-2.1" -TestName "Owner Login Success" -Passed $false -Details $response.Error
    $ownerToken = $null
}

# TC-2.2: Renter Login - Valid Credentials
Write-TestCase "TC-2.2" "Renter Login with Valid Credentials"
Write-Step "POST /auth/login with renter credentials"
$renterCreds = @{ email = $renterEmail; password = $renterPassword }
$response = Request-API -Method "POST" -Url "$baseUrl/auth/login" -Body $renterCreds

if ($response.Success -and $response.Content.token) {
    $renterToken = $response.Content.token
    $renterId = $response.Content.userId
    Record-Result -TestId "TC-2.2" -TestName "Renter Login Success" -Passed $true
    Write-Step "Token received, Renter ID: $renterId"
}
else {
    Record-Result -TestId "TC-2.2" -TestName "Renter Login Success" -Passed $false -Details $response.Error
    $renterToken = $null
}

# TC-2.3: Login with Invalid Password
Write-TestCase "TC-2.3" "Login with Invalid Password (Negative Test)"
Write-Step "POST /auth/login with wrong password"
$invalidCreds = @{ email = $ownerEmail; password = "wrongpassword123" }
$response = Request-API -Method "POST" -Url "$baseUrl/auth/login" -Body $invalidCreds -ExpectError $true

if (-not $response.Success -or $response.StatusCode -eq 401 -or $response.StatusCode -eq 403) {
    Record-Result -TestId "TC-2.3" -TestName "Invalid Login Rejected" -Passed $true
}
else {
    Record-Result -TestId "TC-2.3" -TestName "Invalid Login Rejected" -Passed $false -Details "Expected 401/403, got $($response.StatusCode)"
}

# TC-2.4: Login with Non-existent User
Write-TestCase "TC-2.4" "Login with Non-existent Email (Negative Test)"
Write-Step "POST /auth/login with non-existent email"
$nonExistentCreds = @{ email = "nonexistent@test.com"; password = "test123" }
$response = Request-API -Method "POST" -Url "$baseUrl/auth/login" -Body $nonExistentCreds -ExpectError $true

if (-not $response.Success) {
    Record-Result -TestId "TC-2.4" -TestName "Non-existent User Rejected" -Passed $true
}
else {
    Record-Result -TestId "TC-2.4" -TestName "Non-existent User Rejected" -Passed $false -Details "Login should have failed"
}

# ===============================================================================
# TEST SECTION 3: USER REGISTRATION TESTS
# ===============================================================================
Write-TestHeader "SECTION 3: USER REGISTRATION TESTS"

$testUserEmail = "testuser_$(Get-Random -Maximum 99999)@gmail.com"

# TC-3.1: Register New User
Write-TestCase "TC-3.1" "Register New User"
Write-Step "POST /users/register with new user data"
$newUserData = @{
    name     = "Test User"
    email    = $testUserEmail
    password = "test@123"
    phone    = "9876543210"
    role     = "RENTER"
}
$response = Request-API -Method "POST" -Url "$baseUrl/users/register" -Body $newUserData

if ($response.Success) {
    Record-Result -TestId "TC-3.1" -TestName "User Registration Success" -Passed $true
    Write-Step "User registered: $testUserEmail"
}
else {
    Record-Result -TestId "TC-3.1" -TestName "User Registration Success" -Passed $false -Details $response.Error
}

# TC-3.2: Register Duplicate User (Negative Test)
Write-TestCase "TC-3.2" "Register Duplicate User (Negative Test)"
Write-Step "POST /users/register with existing email"
$response = Request-API -Method "POST" -Url "$baseUrl/users/register" -Body $newUserData -ExpectError $true

if (-not $response.Success -or $response.StatusCode -ge 400) {
    Record-Result -TestId "TC-3.2" -TestName "Duplicate User Rejected" -Passed $true
}
else {
    Record-Result -TestId "TC-3.2" -TestName "Duplicate User Rejected" -Passed $false -Details "Duplicate registration should fail"
}

# TC-3.3: Login with Newly Registered User
Write-TestCase "TC-3.3" "Login with Newly Registered User"
Write-Step "POST /auth/login with new user credentials"
$newUserCreds = @{ email = $testUserEmail; password = "test@123" }
$response = Request-API -Method "POST" -Url "$baseUrl/auth/login" -Body $newUserCreds

if ($response.Success -and $response.Content.token) {
    Record-Result -TestId "TC-3.3" -TestName "New User Login Success" -Passed $true
}
else {
    Record-Result -TestId "TC-3.3" -TestName "New User Login Success" -Passed $false -Details $response.Error
}

# ===============================================================================
# TEST SECTION 4: ITEM SERVICE TESTS (OWNER)
# ===============================================================================
Write-TestHeader "SECTION 4: ITEM SERVICE TESTS"

$ownerHeaders = @{ Authorization = "Bearer $ownerToken" }
$renterHeaders = @{ Authorization = "Bearer $renterToken" }

# TC-4.1: Get Owner's Items
Write-TestCase "TC-4.1" "Get Owner's Items"
Write-Step "GET /items/owner/{ownerId}"
$response = Request-API -Method "GET" -Url "$baseUrl/items/owner/$ownerId" -Headers $ownerHeaders

if ($response.Success) {
    Record-Result -TestId "TC-4.1" -TestName "Get Owner Items" -Passed $true
    $ownerItemCount = if ($response.Content -is [System.Array]) { $response.Content.Count } else { 1 }
    Write-Step "Found $ownerItemCount items for owner"
}
else {
    Record-Result -TestId "TC-4.1" -TestName "Get Owner Items" -Passed $false -Details $response.Error
}

# TC-4.2: Add New Item
Write-TestCase "TC-4.2" "Add New Item (Owner)"
Write-Step "POST /items/addItem"
$newItemData = @{
    itemName    = "Test Camera $(Get-Random -Maximum 9999)"
    description = "Professional DSLR Camera for rent - Test Item"
    pricePerDay = 350.0
    categoryId  = 1  # Electronics
    ownerId     = $ownerId
    imageUrl    = "https://example.com/camera.png"
}
$response = Request-API -Method "POST" -Url "$baseUrl/items/addItem" -Headers $ownerHeaders -Body $newItemData

if ($response.Success -and $response.Content.id) {
    $newItemId = $response.Content.id
    Record-Result -TestId "TC-4.2" -TestName "Add New Item" -Passed $true
    Write-Step "Created Item ID: $newItemId"
}
else {
    Record-Result -TestId "TC-4.2" -TestName "Add New Item" -Passed $false -Details $response.Error
    $newItemId = $null
}

# TC-4.3: Get Available Items
Write-TestCase "TC-4.3" "Get Available Items"
Write-Step "GET /items/available"
$response = Request-API -Method "GET" -Url "$baseUrl/items/available" -Headers $renterHeaders

if ($response.Success) {
    $availableItems = $response.Content
    $itemCount = if ($availableItems -is [System.Array]) { $availableItems.Count } else { 1 }
    Record-Result -TestId "TC-4.3" -TestName "Get Available Items" -Passed $true
    Write-Step "Found $itemCount available items"
}
else {
    Record-Result -TestId "TC-4.3" -TestName "Get Available Items" -Passed $false -Details $response.Error
}

# TC-4.4: Verify New Item in Available List
Write-TestCase "TC-4.4" "Verify New Item Appears in Available List"
if ($newItemId) {
    $found = $false
    if ($availableItems -is [System.Array]) {
        foreach ($item in $availableItems) {
            if ($item.id -eq $newItemId) { $found = $true; break }
        }
    }
    elseif ($availableItems.id -eq $newItemId) {
        $found = $true
    }
    Record-Result -TestId "TC-4.4" -TestName "New Item in Available List" -Passed $found -Details $(if (-not $found) { "Item ID $newItemId not found in list" } else { "" })
}
else {
    Record-Result -TestId "TC-4.4" -TestName "New Item in Available List" -Passed $false -Details "No item was created"
}

# TC-4.5: Get Single Item Details
Write-TestCase "TC-4.5" "Get Single Item Details"
if ($newItemId) {
    Write-Step "GET /items/$newItemId"
    $response = Request-API -Method "GET" -Url "$baseUrl/items/$newItemId" -Headers $ownerHeaders
    
    if ($response.Success -and $response.Content.id -eq $newItemId) {
        Record-Result -TestId "TC-4.5" -TestName "Get Item Details" -Passed $true
        Write-Step "Item Name: $($response.Content.itemName)"
    }
    else {
        Record-Result -TestId "TC-4.5" -TestName "Get Item Details" -Passed $false -Details $response.Error
    }
}
else {
    Record-Result -TestId "TC-4.5" -TestName "Get Item Details" -Passed $false -Details "Skipped - no item created"
}

# TC-4.6: Update Item
Write-TestCase "TC-4.6" "Update Item Details"
if ($newItemId) {
    Write-Step "PUT /items/$newItemId"
    $updateData = @{
        itemName    = "Updated Camera Pro"
        description = "Updated description - Premium DSLR"
        pricePerDay = 400.0
        categoryId  = 1
        ownerId     = $ownerId
        imageUrl    = "https://example.com/camera-updated.png"
    }
    $response = Request-API -Method "PUT" -Url "$baseUrl/items/$newItemId" -Headers $ownerHeaders -Body $updateData
    
    if ($response.Success) {
        Record-Result -TestId "TC-4.6" -TestName "Update Item" -Passed $true
        Write-Step "Item updated successfully"
    }
    else {
        Record-Result -TestId "TC-4.6" -TestName "Update Item" -Passed $false -Details $response.Error
    }
}
else {
    Record-Result -TestId "TC-4.6" -TestName "Update Item" -Passed $false -Details "Skipped - no item created"
}

# TC-4.7: Get Items by Category
Write-TestCase "TC-4.7" "Get Items by Category"
Write-Step "GET /items/category/1 (Electronics)"
$response = Request-API -Method "GET" -Url "$baseUrl/items/category/1" -Headers $ownerHeaders

if ($response.Success) {
    Record-Result -TestId "TC-4.7" -TestName "Get Items by Category" -Passed $true
}
else {
    Record-Result -TestId "TC-4.7" -TestName "Get Items by Category" -Passed $false -Details $response.Error
}

# ===============================================================================
# TEST SECTION 5: BOOKING SERVICE TESTS
# ===============================================================================
Write-TestHeader "SECTION 5: BOOKING SERVICE TESTS"

# TC-5.1: Create New Booking
Write-TestCase "TC-5.1" "Create New Booking (Renter)"
$startDate = (Get-Date).AddDays(5).ToString("yyyy-MM-dd")
$endDate = (Get-Date).AddDays(7).ToString("yyyy-MM-dd")

if ($newItemId) {
    Write-Step "POST /bookings for item $newItemId"
    $bookingData = @{
        itemId    = $newItemId
        renterId  = $renterId
        ownerId   = $ownerId
        startDate = $startDate
        endDate   = $endDate
    }
    $response = Request-API -Method "POST" -Url "$baseUrl/bookings" -Headers $renterHeaders -Body $bookingData
    
    if ($response.Success -and $response.Content.id) {
        $bookingId = $response.Content.id
        Record-Result -TestId "TC-5.1" -TestName "Create Booking" -Passed $true
        Write-Step "Created Booking ID: $bookingId, Status: $($response.Content.status)"
    }
    else {
        Record-Result -TestId "TC-5.1" -TestName "Create Booking" -Passed $false -Details $response.Error
        $bookingId = $null
    }
}
else {
    Record-Result -TestId "TC-5.1" -TestName "Create Booking" -Passed $false -Details "Skipped - no item available"
    $bookingId = $null
}

# TC-5.2: Verify Booking Status is REQUESTED
Write-TestCase "TC-5.2" "Verify Booking Initial Status is REQUESTED"
if ($bookingId) {
    Write-Step "GET /bookings/$bookingId"
    $response = Request-API -Method "GET" -Url "$baseUrl/bookings/$bookingId" -Headers $renterHeaders
    
    if ($response.Success -and $response.Content.status -eq "REQUESTED") {
        Record-Result -TestId "TC-5.2" -TestName "Booking Status REQUESTED" -Passed $true
    }
    else {
        $actualStatus = if ($response.Content) { $response.Content.status } else { "N/A" }
        Record-Result -TestId "TC-5.2" -TestName "Booking Status REQUESTED" -Passed $false -Details "Status: $actualStatus"
    }
}
else {
    Record-Result -TestId "TC-5.2" -TestName "Booking Status REQUESTED" -Passed $false -Details "No booking created"
}

# TC-5.3: Get Renter's Bookings
Write-TestCase "TC-5.3" "Get Renter's Bookings"
Write-Step "GET /bookings/renter/$renterId"
$response = Request-API -Method "GET" -Url "$baseUrl/bookings/renter/$renterId" -Headers $renterHeaders

if ($response.Success) {
    $renterBookings = $response.Content
    $bookingCount = if ($renterBookings -is [System.Array]) { $renterBookings.Count } else { 1 }
    Record-Result -TestId "TC-5.3" -TestName "Get Renter Bookings" -Passed $true
    Write-Step "Found $bookingCount bookings for renter"
}
else {
    Record-Result -TestId "TC-5.3" -TestName "Get Renter Bookings" -Passed $false -Details $response.Error
}

# TC-5.4: Get Owner's Booking Requests
Write-TestCase "TC-5.4" "Get Owner's Booking Requests"
Write-Step "GET /bookings/owner/$ownerId"
$response = Request-API -Method "GET" -Url "$baseUrl/bookings/owner/$ownerId" -Headers $ownerHeaders

if ($response.Success) {
    Record-Result -TestId "TC-5.4" -TestName "Get Owner Booking Requests" -Passed $true
}
else {
    Record-Result -TestId "TC-5.4" -TestName "Get Owner Booking Requests" -Passed $false -Details $response.Error
}

# TC-5.5: Owner Approves Booking
Write-TestCase "TC-5.5" "Owner Approves Booking"
if ($bookingId) {
    Write-Step "PUT /bookings/$bookingId/approve"
    $response = Request-API -Method "PUT" -Url "$baseUrl/bookings/$bookingId/approve" -Headers $ownerHeaders
    
    if ($response.Success -and $response.Content.status -eq "APPROVED") {
        Record-Result -TestId "TC-5.5" -TestName "Approve Booking" -Passed $true
        Write-Step "Booking status changed to APPROVED"
    }
    else {
        Record-Result -TestId "TC-5.5" -TestName "Approve Booking" -Passed $false -Details $response.Error
    }
}
else {
    Record-Result -TestId "TC-5.5" -TestName "Approve Booking" -Passed $false -Details "No booking to approve"
}

# TC-5.6: Verify Item Marked as Unavailable After Approval
Write-TestCase "TC-5.6" "Verify Item Unavailable After Booking Approval"
if ($newItemId) {
    Write-Step "GET /items/$newItemId to check availability"
    $response = Request-API -Method "GET" -Url "$baseUrl/items/$newItemId" -Headers $ownerHeaders
    
    if ($response.Success) {
        $isAvailable = $response.Content.available
        if ($isAvailable -eq $false -or $isAvailable -eq 0) {
            Record-Result -TestId "TC-5.6" -TestName "Item Marked Unavailable" -Passed $true
        }
        else {
            Record-Result -TestId "TC-5.6" -TestName "Item Marked Unavailable" -Passed $false -Details "Item still shows as available"
        }
    }
    else {
        Record-Result -TestId "TC-5.6" -TestName "Item Marked Unavailable" -Passed $false -Details $response.Error
    }
}
else {
    Record-Result -TestId "TC-5.6" -TestName "Item Marked Unavailable" -Passed $false -Details "No item to check"
}

# ===============================================================================
# TEST SECTION 6: PAYMENT SERVICE TESTS
# ===============================================================================
Write-TestHeader "SECTION 6: PAYMENT SERVICE TESTS"

# Calculate payment amount (2 days * 400 price = 800)
$daysBooked = 2
$pricePerDay = 400.0
$correctAmount = $daysBooked * $pricePerDay

# TC-6.1: Make Payment for Approved Booking
Write-TestCase "TC-6.1" "Make Payment for Approved Booking"
if ($bookingId) {
    Write-Step "POST /payments"
    $paymentData = @{
        bookingId     = $bookingId
        paymentMethod = "UPI"
        amount        = $correctAmount
        status        = "SUCCESS"
    }
    $response = Request-API -Method "POST" -Url "$baseUrl/payments" -Headers $renterHeaders -Body $paymentData
    
    if ($response.Success) {
        Record-Result -TestId "TC-6.1" -TestName "Make Payment" -Passed $true
        Write-Step "Payment successful, Amount: $correctAmount"
    }
    else {
        Record-Result -TestId "TC-6.1" -TestName "Make Payment" -Passed $false -Details $response.Error
    }
}
else {
    Record-Result -TestId "TC-6.1" -TestName "Make Payment" -Passed $false -Details "No booking available"
}

# TC-6.2: Verify Booking Status Changed to CONFIRMED
Write-TestCase "TC-6.2" "Verify Booking Status is CONFIRMED After Payment"
if ($bookingId) {
    Write-Step "GET /bookings/$bookingId"
    $response = Request-API -Method "GET" -Url "$baseUrl/bookings/$bookingId" -Headers $renterHeaders
    
    if ($response.Success -and $response.Content.status -eq "CONFIRMED") {
        Record-Result -TestId "TC-6.2" -TestName "Booking Status CONFIRMED" -Passed $true
    }
    else {
        $actualStatus = if ($response.Content) { $response.Content.status } else { "N/A" }
        Record-Result -TestId "TC-6.2" -TestName "Booking Status CONFIRMED" -Passed $false -Details "Status: $actualStatus"
    }
}
else {
    Record-Result -TestId "TC-6.2" -TestName "Booking Status CONFIRMED" -Passed $false -Details "No booking to verify"
}

# ===============================================================================
# TEST SECTION 7: NEGATIVE TESTS / EDGE CASES
# ===============================================================================
Write-TestHeader "SECTION 7: NEGATIVE TESTS & EDGE CASES"

# TC-7.1: Access Protected Endpoint Without Token
Write-TestCase "TC-7.1" "Access Protected Endpoint Without Token"
Write-Step "GET /items/owner/$ownerId without Authorization header"
$response = Request-API -Method "GET" -Url "$baseUrl/items/owner/$ownerId" -ExpectError $true

if (-not $response.Success -or $response.StatusCode -eq 401 -or $response.StatusCode -eq 403) {
    Record-Result -TestId "TC-7.1" -TestName "Unauthorized Access Blocked" -Passed $true
}
else {
    Record-Result -TestId "TC-7.1" -TestName "Unauthorized Access Blocked" -Passed $false -Details "Should have returned 401/403"
}

# TC-7.2: Access with Invalid Token
Write-TestCase "TC-7.2" "Access with Invalid Token"
Write-Step "GET /items/owner/$ownerId with invalid token"
$invalidHeaders = @{ Authorization = "Bearer invalid.token.here" }
$response = Request-API -Method "GET" -Url "$baseUrl/items/owner/$ownerId" -Headers $invalidHeaders -ExpectError $true

if (-not $response.Success -or $response.StatusCode -eq 401 -or $response.StatusCode -eq 403) {
    Record-Result -TestId "TC-7.2" -TestName "Invalid Token Rejected" -Passed $true
}
else {
    Record-Result -TestId "TC-7.2" -TestName "Invalid Token Rejected" -Passed $false -Details "Should have returned 401/403"
}

# TC-7.3: Create Booking for Already Booked Item
Write-TestCase "TC-7.3" "Create Booking for Already Booked Item (Double Booking Test)"
if ($newItemId) {
    Write-Step "POST /bookings for item that's already booked"
    $doubleBookingData = @{
        itemId    = $newItemId
        renterId  = $renterId
        ownerId   = $ownerId
        startDate = $startDate
        endDate   = $endDate
    }
    $response = Request-API -Method "POST" -Url "$baseUrl/bookings" -Headers $renterHeaders -Body $doubleBookingData -ExpectError $true
    
    if (-not $response.Success -or $response.StatusCode -ge 400) {
        Record-Result -TestId "TC-7.3" -TestName "Double Booking Prevented" -Passed $true
    }
    else {
        Record-Result -TestId "TC-7.3" -TestName "Double Booking Prevented" -Passed $false -Details "Double booking should be rejected"
    }
}
else {
    Record-Result -TestId "TC-7.3" -TestName "Double Booking Prevented" -Passed $false -Details "Skipped - no item to test"
}

# TC-7.4: Get Non-existent Item
Write-TestCase "TC-7.4" "Get Non-existent Item"
Write-Step "GET /items/99999"
$response = Request-API -Method "GET" -Url "$baseUrl/items/99999" -Headers $ownerHeaders -ExpectError $true

if (-not $response.Success -or $response.StatusCode -eq 404) {
    Record-Result -TestId "TC-7.4" -TestName "Non-existent Item Returns 404" -Passed $true
}
else {
    Record-Result -TestId "TC-7.4" -TestName "Non-existent Item Returns 404" -Passed $false -Details "Expected 404"
}

# TC-7.5: Get Non-existent Booking
Write-TestCase "TC-7.5" "Get Non-existent Booking"
Write-Step "GET /bookings/99999"
$response = Request-API -Method "GET" -Url "$baseUrl/bookings/99999" -Headers $renterHeaders -ExpectError $true

if (-not $response.Success -or $response.StatusCode -eq 404) {
    Record-Result -TestId "TC-7.5" -TestName "Non-existent Booking Returns 404" -Passed $true
}
else {
    Record-Result -TestId "TC-7.5" -TestName "Non-existent Booking Returns 404" -Passed $false -Details "Expected 404"
}

# ===============================================================================
# TEST SECTION 8: BOOKING REJECTION FLOW
# ===============================================================================
Write-TestHeader "SECTION 8: BOOKING REJECTION FLOW"

# Create another item for rejection test
Write-TestCase "TC-8.1" "Create Item for Rejection Test"
$rejectTestItem = @{
    itemName    = "Reject Test Item $(Get-Random -Maximum 9999)"
    description = "Item for testing rejection flow"
    pricePerDay = 200.0
    categoryId  = 2
    ownerId     = $ownerId
    imageUrl    = "https://example.com/reject-item.png"
}
$response = Request-API -Method "POST" -Url "$baseUrl/items/addItem" -Headers $ownerHeaders -Body $rejectTestItem

if ($response.Success -and $response.Content.id) {
    $rejectItemId = $response.Content.id
    Record-Result -TestId "TC-8.1" -TestName "Create Reject Test Item" -Passed $true
    Write-Step "Created Item ID: $rejectItemId"
}
else {
    Record-Result -TestId "TC-8.1" -TestName "Create Reject Test Item" -Passed $false -Details $response.Error
    $rejectItemId = $null
}

# Create booking for rejection
Write-TestCase "TC-8.2" "Create Booking for Rejection Test"
if ($rejectItemId) {
    $rejectBookingData = @{
        itemId    = $rejectItemId
        renterId  = $renterId
        ownerId   = $ownerId
        startDate = (Get-Date).AddDays(10).ToString("yyyy-MM-dd")
        endDate   = (Get-Date).AddDays(12).ToString("yyyy-MM-dd")
    }
    $response = Request-API -Method "POST" -Url "$baseUrl/bookings" -Headers $renterHeaders -Body $rejectBookingData
    
    if ($response.Success -and $response.Content.id) {
        $rejectBookingId = $response.Content.id
        Record-Result -TestId "TC-8.2" -TestName "Create Booking for Reject" -Passed $true
        Write-Step "Created Booking ID: $rejectBookingId"
    }
    else {
        Record-Result -TestId "TC-8.2" -TestName "Create Booking for Reject" -Passed $false -Details $response.Error
        $rejectBookingId = $null
    }
}
else {
    Record-Result -TestId "TC-8.2" -TestName "Create Booking for Reject" -Passed $false -Details "No item available"
    $rejectBookingId = $null
}

# Reject the booking
Write-TestCase "TC-8.3" "Owner Rejects Booking"
if ($rejectBookingId) {
    Write-Step "PUT /bookings/$rejectBookingId/reject"
    $response = Request-API -Method "PUT" -Url "$baseUrl/bookings/$rejectBookingId/reject" -Headers $ownerHeaders
    
    if ($response.Success -and $response.Content.status -eq "REJECTED") {
        Record-Result -TestId "TC-8.3" -TestName "Reject Booking" -Passed $true
        Write-Step "Booking status changed to REJECTED"
    }
    else {
        Record-Result -TestId "TC-8.3" -TestName "Reject Booking" -Passed $false -Details $response.Error
    }
}
else {
    Record-Result -TestId "TC-8.3" -TestName "Reject Booking" -Passed $false -Details "No booking to reject"
}

# ===============================================================================
# TEST SECTION 9: CLEANUP / DELETE TESTS
# ===============================================================================
Write-TestHeader "SECTION 9: DELETE OPERATIONS"

# TC-9.1: Delete Item
Write-TestCase "TC-9.1" "Delete Item (Owner)"
if ($rejectItemId) {
    Write-Step "DELETE /items/$rejectItemId"
    $response = Request-API -Method "DELETE" -Url "$baseUrl/items/$rejectItemId" -Headers $ownerHeaders
    
    if ($response.Success -or $response.StatusCode -eq 200 -or $response.StatusCode -eq 204) {
        Record-Result -TestId "TC-9.1" -TestName "Delete Item" -Passed $true
    }
    else {
        Record-Result -TestId "TC-9.1" -TestName "Delete Item" -Passed $false -Details $response.Error
    }
}
else {
    Record-Result -TestId "TC-9.1" -TestName "Delete Item" -Passed $false -Details "No item to delete"
}

# TC-9.2: Verify Deleted Item Not Found
Write-TestCase "TC-9.2" "Verify Deleted Item Returns 404"
if ($rejectItemId) {
    Write-Step "GET /items/$rejectItemId (should fail)"
    $response = Request-API -Method "GET" -Url "$baseUrl/items/$rejectItemId" -Headers $ownerHeaders -ExpectError $true
    
    if (-not $response.Success -or $response.StatusCode -eq 404) {
        Record-Result -TestId "TC-9.2" -TestName "Deleted Item Not Found" -Passed $true
    }
    else {
        Record-Result -TestId "TC-9.2" -TestName "Deleted Item Not Found" -Passed $false -Details "Item should not exist"
    }
}
else {
    Record-Result -TestId "TC-9.2" -TestName "Deleted Item Not Found" -Passed $false -Details "Skipped"
}

# ===============================================================================
# TEST RESULTS SUMMARY
# ===============================================================================
Write-Host "`n"
Write-Host ("=" * 70) -ForegroundColor Cyan
Write-Host "                    TEST RESULTS SUMMARY" -ForegroundColor Cyan
Write-Host ("=" * 70) -ForegroundColor Cyan
Write-Host ""
Write-Host "  Total Tests: $totalTests" -ForegroundColor White
Write-Host "  Passed:      $passedTests" -ForegroundColor Green
Write-Host "  Failed:      $failedTests" -ForegroundColor $(if ($failedTests -gt 0) { "Red" } else { "Green" })
Write-Host "  Pass Rate:   $([math]::Round(($passedTests / $totalTests) * 100, 1))%" -ForegroundColor $(if ($failedTests -eq 0) { "Green" } else { "Yellow" })
Write-Host ""

# Detailed Results Table
Write-Host "DETAILED RESULTS:" -ForegroundColor Yellow
Write-Host ("-" * 70)
Write-Host ("{0,-10} {1,-40} {2,-6}" -f "Test ID", "Test Name", "Status")
Write-Host ("-" * 70)

foreach ($result in $testResults) {
    $statusColor = if ($result.Status -eq "PASS") { "Green" } else { "Red" }
    Write-Host ("{0,-10} {1,-40} " -f $result.TestId, $result.TestName) -NoNewline
    Write-Host ("{0,-6}" -f $result.Status) -ForegroundColor $statusColor
}

Write-Host ("-" * 70)
Write-Host ""

# Export Results to File
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$reportPath = "test_results_$timestamp.json"
$testResults | ConvertTo-Json -Depth 5 | Out-File -FilePath $reportPath -Encoding UTF8
Write-Host "Test results exported to: $reportPath" -ForegroundColor Gray

if ($failedTests -eq 0) {
    Write-Host "`n✅ ALL TESTS PASSED! Your RentIt application is working correctly." -ForegroundColor Green
}
else {
    Write-Host "`n⚠️  Some tests failed. Please review the failed test cases above." -ForegroundColor Yellow
}

Write-Host "`nTest completed at: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Gray
