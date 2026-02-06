
# RentIt Application Overview

## 1. API Endpoints Explanation

### User Service
**Base URL:** `/users`, `/auth`

*   **Login** (`POST /auth/login`)
    *   **What it does:** Allows a user to log in to the application.
    *   **Who uses it:** Any registered user.

*   **Register** (`POST /users/register`)
    *   **What it does:** Creates a new user account.
    *   **Who uses it:** New users signing up.

*   **Get User Details** (`GET /users/{id}`)
    *   **What it does:** Retrieves information about a specific user using their unique ID.
    *   **Who uses it:** The system (to show profile info).

*   **List All Users** (`GET /users/display`)
    *   **What it does:** Shows a list of all registered users in the system.
    *   **Who uses it:** Admins or for testing purposes.

### Item Service
**Base URL:** `/items`, `/categories`

#### Categories
*   **Add Category** (`POST /categories`)
    *   **What it does:** Creates a new category for items (e.g., "Electronics", "Furniture").
    *   **Who uses it:** Owners (people who rent out items).
*   **List Categories** (`GET /categories`)
    *   **What it does:** Shows all available item categories.
    *   **Who uses it:** Everyone (to browse items).

#### Items
*   **Add Item** (`POST /items/addItem`)
    *   **What it does:** Adds a new item to be rented out.
    *   **Who uses it:** Owners.

*   **Update Item** (`PUT /items/{id}`)
    *   **What it does:** Updates the details of an existing item.
    *   **Who uses it:** Owners.

*   **Upload Image** (`POST /items/upload`)
    *   **What it does:** Uploads a picture for an item.
    *   **Who uses it:** Owners.

*   **Get Item Details** (`GET /items/{id}`)
    *   **What it does:** Shows the full details of a single item.
    *   **Who uses it:** Everyone.

*   **Get Items by Category** (`GET /items/category/{categoryId}`)
    *   **What it does:** Lists all items that belong to a specific category.
    *   **Who uses it:** Everyone.

*   **Get Items by Owner** (`GET /items/owner/{ownerId}`)
    *   **What it does:** Lists all items belonging to a specific owner.
    *   **Who uses it:** Owners (to see their inventory).

*   **Get Available Items** (`GET /items/available`)
    *   **What it does:** Lists all items that are currently free to rent.
    *   **Who uses it:** Renters.

*   **Delete Item** (`DELETE /items/{id}`)
    *   **What it does:** Removes an item from the system.
    *   **Who uses it:** Owners.

*   **Mark as Booked** (`PUT /items/{id}/book`)
    *   **What it does:** Sets an item's status to "occupied".
    *   **Who uses it:** System (when a booking is confirmed).

*   **Mark as Available** (`PUT /items/{id}/available`)
    *   **What it does:** Sets an item's status back to "free".
    *   **Who uses it:** System (when a rental ends).

### Booking Service
**Base URL:** `/bookings`

*   **Create Booking** (`POST /bookings`)
    *   **What it does:** Requests to rent an item.
    *   **Who uses it:** Renters.

*   **Approve Booking** (`PUT /bookings/{id}/approve`)
    *   **What it does:** The owner agrees to rent the item to the requester.
    *   **Who uses it:** Owners.

*   **Reject Booking** (`PUT /bookings/{id}/reject`)
    *   **What it does:** The owner declines the rental request.
    *   **Who uses it:** Owners.

*   **Confirm Booking** (`PUT /bookings/{id}/confirm`)
    *   **What it does:** Finalizes the booking (usually after payment).
    *   **Who uses it:** System/Payment Service.

*   **Cancel Booking** (`PUT /bookings/{id}/cancel`)
    *   **What it does:** Cancels a booking request.
    *   **Who uses it:** Renters.

*   **Get Owner's Bookings** (`GET /bookings/owner/{ownerId}`)
    *   **What it does:** Shows all requests and rentals for an owner's items.
    *   **Who uses it:** Owners.

*   **Get Renter's Bookings** (`GET /bookings/renter/{renterId}`)
    *   **What it does:** Shows all rentals a user has made.
    *   **Who uses it:** Renters.

*   **Get Booking Details** (`GET /bookings/{id}`)
    *   **What it does:** Shows details of a specific booking.
    *   **Who uses it:** System.

### Payment Service
**Base URL:** `/payments`

*   **Make Payment** (`POST /payments`)
    *   **What it does:** Processes the payment for a confirmed booking.
    *   **Who uses it:** Renters.

### Logging Service
**Base URL:** `/api/logs`

*   **Log Message** (`POST /api/logs`)
    *   **What it does:** Saves a log message for system monitoring.
    *   **Who uses it:** Other services (for debugging).

---

## 2. Data Flow (How Services Interact)

The RentIt application is built using a **Microservices Architecture**, where different parts of the app act as independent services that talk to each other.

1.  **User Service (The Identity Provider)**
    *   When a user logs in, the User Service checks their credentials.
    *   It doesn't talk much to other services but is the "source of truth" for who a user is. Other services might call it to get a user's name or details (e.g., "Whoever has ID 5, tell me their name").

2.  **Item Service (The Inventory)**
    *   This service manages the items. It largely works alone when adding or listing items.
    *   **Interaction:** It receives updates from the **Booking Service**. When an item is booked, the Booking Service tells the Item Service, "Hey, mark Item #10 as UNAVAILABLE."

3.  **Booking Service (The Coordinator)**
    *   This is the busiest service.
    *   **Creation:** When a booking is created, it calls the **Item Service** to check, "Is this item actually available?"
    *   **Enrichment:** When showing a list of bookings, it has only IDs (User ID 5, Item ID 10). It calls the **User Service** to find out "User 5 is John" and the **Item Service** to find out "Item 10 is a Drill".
    *   **Status Changes:** When a booking is approved or cancelled, it calls the **Item Service** to update the item's status (Booked vs. Available).
    *   **Logging:** It sends activity logs (like "Booking Approved") to the **Logging Service**.

4.  **Payment Service (The Transaction Processor)**
    *   When a user pays, this service processes the transaction.
    *   **Interaction:** After a successful payment, it calls the **Booking Service** to say, "Payment received! You can now Confirm Booking #123."

5.  **Logging Service (The Recorder)**
    *   It listens for messages from all other services and writes them down so developers can see what's happening.

---

## 3. Security & JWT Authentication

### How the Application is Secured
The application uses **JWT (JSON Web Tokens)** to secure its endpoints. This is like a digital passport.

1.  **Login (The Check-in):**
    *   You send your username and password to the `/auth/login` endpoint.
    *   If correct, the generic `UserService` creates a **JWT**. This token contains your ID, your email, and your **Role** (e.g., "OWNER" or "RENTER").
    *   This token is signed with a **Secret Key** (`myjwtsecretkey...`). This signature acts like a wax seal; if anyone tries to change the data inside (like changing "RENTER" to "ADMIN"), the seal breaks and the token is rejected.

2.  **Authentication (The Bouncer):**
    *   **`JwtAuthenticationFilter.java`**: This is the bouncer at the door. Every time you make a request, this filter checks your request header for the "Authorization" token.
    *   It validates the "wax seal" (signature) using the secret key.
    *   If valid, it lets you in and tells the rest of the app who you are and what role you have.

3.  **Authorization (The VIP Area):**
    *   **`RoleValidator.java`**: Even if you are logged in, you can't go everywhere.
    *   Specific endpoints check your role. For example, the "Add Item" endpoint calls `RoleValidator.requireRole(request, "OWNER")`.
    *   If you are a "RENTER", this validator sees that and throws an error ("Access denied"), blocking you from adding items.

---

## 4. Annotations Explained

Here are the common "stickers" (annotations) used in the code and what they mean:

### Basic Spring Boot
*   `@RestController`: Tells Spring "This class handles web requests" (like a waiter taking orders).
*   `@RequestMapping("/path")`: "All requests starting with this address should come to this class."
*   `@GetMapping`, `@PostMapping`, `@PutMapping`, `@DeleteMapping`: These handle specific actions—Getting data, Posting new data, Putting (updating) data, and Deleting data.
*   `@RequestBody`: "Take the data sent in this request/message and turn it into this Java object."
*   `@PathVariable`: "Take the variable part of the URL (like the ID in `/users/5`) and give it to me."
*   `@RequestParam`: "Take the query parameter (like `?name=john`) and give it to me."
*   `@Autowired` / `@AllArgsConstructor`: "Please automatically find and give me the other services/tools I need to do my job" (Dependency Injection).

### Database (JPA)
*   `@Entity`: "This class represents a table in the database."
*   `@Id`: "This field is the primary key (unique ID) for the table."
*   `@GeneratedValue`: "Please automatically create a new unique ID for every new entry."
*   `@Transactional`: "Treat everything in this method as one big action. If one part fails, undo everything so we don't end up with half-saved data."

### Java / Utilities
*   `@Valid`: "Check if the data coming in follows the rules (e.g., email format is correct) before processing it."
*   `@Override`: "I am replacing a default behavior with my own custom behavior."
