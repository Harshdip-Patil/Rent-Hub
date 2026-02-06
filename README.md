# RentIt - Rental Management System

A full-stack microservices-based rental management application.

## Architecture
- **API Gateway**: Spring Cloud Gateway (8080)
- **User Service**: Identity and Access Management (8081)
- **Item Service**: Asset and Category Management (8082)
- **Booking Service**: Booking Lifecycle Management (8083)
- **Payment Service**: Transaction Management (8084)
- **Logging Service**: .NET C# based central logging (5257)
- **Frontend**: React + Vite + Axios

## Features
- **Role-Based Workflows**: Distinct Owner and Renter dashboards.
- **Secure**: JWT based authentication and authorization.
- **Microservices**: Scalable decoupled architecture using Feign Clients.
- **Asset Management**: Image upload and status tracking for items.
- **Centralized Logging**: All key events (approvals, payments) are logged to a central .NET service.

## Setup Instructions

### Prerequisites
- MySQL
- JDK 17+
- .NET 6/7/8 SDK
- Node.js & npm

### Backend (Spring Boot)
For each service (`user-service`, `item-service`, etc.):
1. Update `application.properties` with your MySQL credentials.
2. Run `mvn spring-boot:run` or use your IDE.

### Logging Service (.NET)
1. Go to `logging-service-dotnet/LoggingService`.
2. Run `dotnet run`.

### Frontend (React)
1. Go to `frontend`.
2. Run `npm install`.
3. Run `npm run dev`.

## Ports
- Gateway: 8080
- User: 8081
- Item: 8082
- Booking: 8083
- Payment: 8084
- .NET Logger: 5257
- React UI: 5173 (default Vite)
