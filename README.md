# SwiftBite – Food Ordering & Delivery Platform

**Developed by CidUSFace Technologies**

SwiftBite is a food ordering and delivery platform prototype designed to connect customers with restaurants and delivery riders through a digital ordering and delivery experience.

The project consists of a Flutter customer application, a separate Flutter rider application, and a Node.js/Express backend connected to MongoDB Atlas.

---

## Project Overview

SwiftBite aims to simplify the food ordering process by allowing customers to browse restaurants, select food, place orders, and view their order history.

It also provides delivery riders with a dedicated application where they can view assigned deliveries, update delivery statuses, and monitor their delivery activity.

## Applications

### 1. Customer Application

The customer application provides the main food ordering experience.

**Features:**
- Customer registration and login.
- Browse available restaurants.
- Browse food items and menus.
- Add food items to cart.
- Checkout and place orders.
- View order success information.
- View order history and order details.
- Manage favourite food items.

### 2. Rider Application

The rider application is a separate Flutter application designed for delivery partners.

**Features:**
- Secure rider login.
- Role-based access for delivery accounts.
- View assigned deliveries.
- View customer and restaurant information.
- View delivery addresses and order totals.
- Start deliveries.
- Update orders to Delivered.
- Separate active and completed delivery sections.
- Dashboard with active, completed, and total delivery statistics.
- Refresh delivery information.
- Rider profile screen.
- Logout functionality.

### 3. Backend API

The backend handles application data, authentication, order management, and communication between the applications and database.

**Features:**
- REST API built with Node.js and Express.
- MongoDB database integration using Mongoose.
- JWT-based authentication.
- Password hashing with bcrypt.
- Protected API routes.
- Customer order management.
- Rider delivery assignment.
- Delivery status management.
- Role-based authorization.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Customer and rider mobile applications |
| Dart | Mobile application development |
| Provider | State management |
| Node.js | Backend runtime |
| Express.js | REST API framework |
| MongoDB Atlas | Cloud database |
| Mongoose | MongoDB object modelling |
| JWT | Authentication |
| bcrypt | Password hashing |
| HTTP | API communication |
| SharedPreferences | Local token storage |

---

## Project Structure

The project is organized into three main applications:

```text
SWIFTBITE/
│
├── swiftbite/                 # Customer Flutter application
│   ├── lib/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── screens/
│   │   ├── services/
│   │   └── widgets/
│   ├── android/
│   ├── ios/
│   └── pubspec.yaml
│
├── swiftbite_rider/           # Rider Flutter application
│   ├── lib/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── screens/
│   │   ├── services/
│   │   └── widgets/
│   ├── android/
│   ├── ios/
│   └── pubspec.yaml
│
└── swiftbite_backend/         # Node.js backend
    ├── src/
    │   ├── middleware/
    │   ├── models/
    │   └── routes/
    ├── package.json
    └── .env.example
```

*Directory structure is representative; adjust it to match the actual GitHub repository.*

---

## Getting Started

### Prerequisites

Install the following before running the project:

- Flutter SDK.
- Dart SDK.
- Node.js and npm.
- MongoDB Atlas account.
- Android Studio or Visual Studio Code.
- An Android emulator or compatible device.

### 1. Clone the Repository

```bash
git clone YOUR_REPOSITORY_URL
```

Navigate into the project directory:

```bash
cd SWIFTBITE
```

### 2. Configure the Backend

Navigate to the backend directory:

```bash
cd swiftbite_backend
```

Install dependencies:

```bash
npm install
```

Create your environment configuration file using the project's environment template.

Configure the required values, including your MongoDB connection string and JWT secret.

**Important:** Never commit your actual `.env` file, database credentials, JWT secrets, or other private configuration values to GitHub.

Start the backend using the development or start script defined in `package.json`.

The API is configured to run on:

```text
http://localhost:5000/api
```

### 3. Run the Customer Application

Open another terminal:

```bash
cd swiftbite
```

Install Flutter dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

### 4. Run the Rider Application

Open another terminal:

```bash
cd swiftbite_rider
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

### API Configuration

Both Flutter applications use an API service to communicate with the backend.

The current development configuration uses:

```dart
http://localhost:5000/api
```

For physical devices or different emulator environments, configure the API base URL to point to an address reachable from the device.

---

## Order and Delivery Workflow

The prototype implements the following order workflow:

1. A customer places an order through the customer application.
2. The backend validates and stores the order.
3. The restaurant order preparation stage is represented by the Preparing status.
4. An authorized administrator assigns an available delivery rider.
5. The assigned rider views the order in the rider application.
6. The rider changes the status to On the way.
7. The rider marks the order as Delivered.
8. The completed order appears in the rider's completed deliveries section.

### Delivery Statuses

| Status | Description |
|---|---|
| Pending | Order has been placed. |
| Preparing | Order is being prepared. |
| On the way | Rider has started delivery. |
| Delivered | Delivery has been completed. |

### API Endpoints

The following rider and administration endpoints are implemented:

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/orders/rider/assigned` | Retrieve deliveries assigned to the authenticated rider. |
| PATCH | `/api/orders/:orderId/status` | Update the status of an assigned delivery. |
| PATCH | `/api/orders/:orderId/assign` | Assign a delivery rider to an eligible order. |

These endpoints use authentication and role-based authorization.

---

## Security and Access Control

Security is an important part of the SwiftBite backend.

The current implementation includes:

- JWT authentication for protected API requests.
- Password hashing using bcrypt.
- Role-based access control.
- Separate customer and delivery account access.
- Rider access restricted to deliveries assigned to that rider.
- Administrative authorization for delivery assignment.
- Public registration defaults to the customer role.
- Privileged roles are not selectable through public registration.

Administrator and delivery accounts must be created or promoted through a trusted administrative process.

---

## Current Development Status

SwiftBite is currently a working prototype.

**Implemented:**
- Customer authentication.
- Restaurant and food browsing.
- Shopping cart and checkout.
- Customer order history.
- Backend order management.
- Rider authentication.
- Rider delivery assignment workflow.
- Rider delivery status updates.
- Active and completed delivery sections.
- Rider dashboard and profile.

**Planned Enhancements:**
- Restaurant owner dashboard.
- Restaurant order management.
- Integrated payment gateway.
- Customer live order tracking.
- Push notifications.
- Improved delivery coordination.
- Production deployment.
- Expanded testing and monitoring.

---

## Future Development

The next development phase will focus on expanding the platform into a more complete food delivery ecosystem.

Planned improvements include a dedicated restaurant management application, online payment processing, real-time order tracking, and enhanced communication between customers, restaurants, and delivery partners.

---

## Contributing

Contributions, suggestions, and feedback are welcome.

For major changes, please open an issue first to discuss the proposed improvements.

---

## Developer

**CidUSFace Technologies**

SwiftBite – Food Ordering & Delivery Platform

---

## License

Licensing and distribution terms would be established by the project owner before public redistribution.

---

**Built with Flutter, Node.js, Express.js, and MongoDB.**