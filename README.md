# canteen-management-system
# QueueBite
## Smart Canteen Pre-Order and Queue Management System

Developed for INFINIX 26 Hackathon.

### Problem Statement

Students spend considerable time waiting in university
canteen queues, particularly during peak hours.
QueueBite enables advance ordering, digital tokens,
dynamic waiting-time estimation and efficient food collection.

### Key Features

- Student registration and authentication
- Role-based student and admin access
- Digital menu and inventory management
- Smart shopping cart
- 100-metre geolocation validation
- 25-second order confirmation timer
- Automatic stock reservation and release
- Cash on pickup
- Simulated UPI payment
- Unique token generation
- Category-based preparation queues
- Dynamic waiting-time estimation
- Live order tracking
- Advance pickup notifications
- Order history and revenue dashboard

### Technology Stack

| Component | Technology |
|-----------|------------|
| Frontend | React, Vite, CSS |
| Backend | Java 21, Spring Boot |
| Security | Spring Security, BCrypt |
| ORM | Spring Data JPA |
| Demo Database | H2 |
| Database Design | MySQL |
| Communication | REST API, Polling |

### Data Structures

| Data Structure | Application | Complexity |
|----------------|-------------|------------|
| Circular Linked List | Preparation queues | O(1) enqueue/dequeue |
| TreeMap | Sorted menu | O(log n) insertion |
| Doubly Linked List + HashMap | Shopping cart | O(1) average lookup/removal |
| PriorityQueue | Expiry scheduling | O(log n) insertion/removal |
| ArrayDeque | Order history | O(1) amortized push/pop |
| HashMap | Active order lookup | O(1) average |

Complexities describe individual data structure operations.
Database access and snapshot reconstruction have additional costs.

### Smart Waiting Time Algorithm

Orders are divided into three preparation categories:

- SNACKS
- COOKING
- MEALS

Each category has an independent preparation queue.

Estimated waiting time considers remaining preparation
time, pending workload and ordered quantity.

For mixed-category orders, the maximum category completion
estimate determines the overall estimated pickup time.

Example:

Samosa preparation: 2 minutes
Dosa preparation: 3 minutes
Sequential estimate: 5 minutes
Parallel estimate: 3 minutes

Potential estimated time reduction: 40% in this example.

### Inventory Management

Available Stock = Total Stock - Reserved Stock

Stock is reserved during checkout.
Expired and cancelled reservations are released.
Physical stock is deducted when food is supplied.

### Project Structure

- frontend/ - React application
- backend/ - Spring Boot REST APIs
- database/ - MySQL schema and seed data

### Running the Application

Requirements: Java 21

Backend:
Open PowerShell inside backend directory.
Set QUEUEBITE_ADMIN_PASSWORD using an environment variable.
Enable the dev profile and location simulation for the demo.
Run .\mvnw.cmd spring-boot:run

Frontend:
Run frontend/Start-QueueBite.cmd with the prebuilt dist folder.
Alternatively use npm ci and npm run build to regenerate it.

Frontend: http://127.0.0.1:5173
Backend: http://localhost:8080/api

### Implementation Status

The working demonstration uses an in-memory H2 database.
The MySQL schema and seed scripts are included separately.
MySQL schema alignment and integration remain pending.
Do not import the schema dump into an existing database
without reviewing its DROP statements.

Online UPI payments are simulated.
Development-only location simulation is supported.
Real GPS validation requires configured canteen coordinates.

### Future Enhancements

- Persistent MySQL integration
- Real payment gateway integration
- Demand forecasting
- Intelligent restocking alerts
- Multiple canteen support

