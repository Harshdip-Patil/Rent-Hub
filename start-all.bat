@echo off
echo ==========================================
echo       Starting RentIt Microservices
echo ==========================================

echo 1. Starting API Gateway (Port 8080)...
start "API Gateway" cmd /k "cd api-gateway && mvnw spring-boot:run"

echo 2. Starting User Service (Port 8081)...
start "User Service" cmd /k "cd user-service && mvnw spring-boot:run"

echo 3. Starting Item Service (Port 8082)...
start "Item Service" cmd /k "cd item-service && mvnw spring-boot:run"

echo 4. Starting Booking Service (Port 8083)...
start "Booking Service" cmd /k "cd booking-service && mvnw spring-boot:run"

echo 5. Starting Payment Service (Port 8084)...
start "Payment Service" cmd /k "cd payment-service && mvnw spring-boot:run"

echo 6. Starting Frontend (Port 5173/5175)...
start "Frontend" cmd /k "cd frontend && npm run dev"

echo ==========================================
echo    All services are launching...
echo    Please wait for Spring Boot to initialize.
echo ==========================================
pause
