# V. Parrot Garage Mobile App

A cross-platform mobile application developed with **Dart and Flutter** for the **Vincent Parrot Garage**.

The application connects to a dedicated **Symfony/PHP REST API** and provides a mobile interface for browsing the garage's used-vehicle inventory, searching and filtering vehicles, viewing detailed vehicle information, browsing vehicle photographs, and sending an enquiry directly to the garage.

The project is part of a complete web and mobile application ecosystem developed by **TECHNI DAN**, combining a Symfony backend/API with a Flutter mobile frontend.

---

## 📱 Project Overview

**V. Parrot Garage Mobile App** is designed as the mobile client for the Vincent Parrot Garage vehicle management platform.

Instead of maintaining a separate vehicle database inside the mobile application, the Flutter application consumes data exposed by the garage's backend API.

The application retrieves vehicle information from the API, converts the JSON responses into strongly typed Dart models, and presents the information through a mobile-oriented user interface.

### Main application workflow

```text
Symfony REST API
       │
       │ JSON / HTTP
       ▼
Flutter HTTP Client
       │
       ▼
VehicleProvider
       │
       ▼
Vehicle Model
       │
       ├── Vehicle List
       ├── Search
       ├── Filters
       └── Vehicle Details
                    │
                    ├── Image Gallery
                    ├── Vehicle Information
                    └── Contact Form
                              │
                              ▼
                       Symfony Contact API
```

This architecture keeps the mobile application focused on presentation, interaction and client-side state management while the Symfony backend remains responsible for the central vehicle data and server-side processing.

---

## ✨ Features

### 🚗 Vehicle catalogue

The application retrieves the available vehicles from the Vincent Parrot Garage REST API.

Each vehicle contains information such as:

- Vehicle title
- Price
- Year
- Mileage
- Category
- Fuel type
- Description
- Available options
- Vehicle photographs
- Unique vehicle identifier

The API response is converted into a Dart `Vehicle` model before being consumed by the interface.

---

### 🔎 Vehicle search

Users can search the vehicle catalogue using the vehicle title.

The search is performed locally against the vehicles already retrieved from the API.

Search input is normalized using lowercase comparison, allowing the filtering process to remain simple and user-friendly.

---

### 🎚️ Advanced vehicle filtering

The application combines several filters to help users find suitable vehicles.

Available filters include:

- Maximum price
- Maximum mileage
- Minimum manufacturing year
- Fuel type
- Text search

The filters can be combined.

For example, a user can search for:

> Diesel vehicles manufactured after a specific year, below a selected price and mileage, matching a specific vehicle name.

The available filter ranges are calculated dynamically from the data returned by the API rather than relying exclusively on hard-coded vehicle values.

---

### ⛽ Dynamic fuel selection

The application extracts the available fuel types from the API response.

The fuel filter is therefore dynamically populated according to the vehicles currently available.

The default option is:

```text
Tous
```

This means that the application does not need a hard-coded list of fuel types for normal operation.

---

### 🔄 Reset filters

A dedicated reset mechanism restores the filtering system to its initial state:

- Search query → empty
- Maximum price → highest available price
- Maximum mileage → highest available mileage
- Minimum year → oldest available year
- Fuel → all fuels

This makes it easy for users to return to the complete vehicle catalogue.

---

## 🚘 Vehicle details

Selecting a vehicle opens a dedicated detail screen.

The detail view presents the vehicle's information in a more complete format, including:

- Vehicle name
- Price
- Manufacturing year
- Mileage
- Fuel
- Category
- Description
- Options
- Photographs

The detail screen also provides access to the contact form for enquiries about the selected vehicle.

---

## 🖼️ Vehicle image gallery

Vehicles can contain multiple photographs.

The application transforms the image information returned by the API into complete image URLs and displays the photographs using a Flutter `PageView`.

Users can swipe horizontally between vehicle images.

The application also keeps track of the current image position so the interface can indicate the user's position within the gallery.

If an image cannot be loaded, the application provides a fallback visual instead of allowing the interface to fail.

---

## 📩 Contact / Enquiry Form

Users can contact the garage directly from the vehicle detail screen.

The enquiry form collects:

- First name
- Last name
- Email address
- Telephone number
- Message

The message is automatically initialized with a reference to the selected vehicle.

For example:

```text
Bonjour, je suis intéressé(e) par le véhicule : Peugeot 308.
```

This creates a direct relationship between the customer enquiry and the vehicle being viewed.

Before submission, the form performs client-side validation.

The application verifies that:

- Required fields are completed
- An email address contains an `@`
- A telephone number is provided
- A message is provided

While the request is being submitted, the interface displays a loading indicator and prevents duplicate submissions.

After the API responds, the application displays a success or failure notification.

---

# 🌐 REST API Integration

The Flutter application communicates with the Vincent Parrot Garage backend through REST endpoints.

### Retrieve vehicles

```http
GET /api/vehicules
```

The application currently calls:

```text
http://vparrotwebapp.technidan.com/api/vehicules
```

The endpoint returns a JSON collection containing the available vehicles.

The Flutter application decodes this response and maps every JSON object to a `Vehicle` instance.

---

### Send a vehicle enquiry

```http
POST /api/contact
```

The application sends a JSON payload similar to:

```json
{
  "vehicule_id": 123,
  "nom": "Dupont",
  "prenom": "Jean",
  "email": "jean@example.com",
  "telephone": "0600000000",
  "message": "Bonjour, je suis intéressé par ce véhicule."
}
```

The backend is responsible for processing the enquiry.

---

## 🏗️ Architecture

The project uses a lightweight Flutter architecture based on **Provider** and `ChangeNotifier`.

The main application layers are:

```text
lib/
├── main.dart
│
├── models/
│   └── vehicle.dart
│
├── providers/
│   └── vehicle_provider.dart
│
├── screens/
│   ├── vehicle_list_screen.dart
│   └── vehicle_detail_screen.dart
│
├── widgets/
│   └── contact_form_dialog.dart
│
└── utils/
    └── formatters.dart
```

### `main.dart`

The application entry point initializes the Flutter application and registers the `VehicleProvider`.

The provider immediately starts loading the vehicle catalogue:

```dart
ChangeNotifierProvider(
  create: (context) => VehicleProvider()..fetchVehicles(),
)
```

The application uses:

- Material 3
- Flutter Material components
- Provider
- A red-based visual identity appropriate for the garage application

---

## 🧠 State Management

Application state is managed through:

```dart
ChangeNotifier
```

with:

```dart
Provider
```

The central state-management class is:

```text
VehicleProvider
```

It maintains:

- Complete vehicle list
- Filtered vehicle list
- Loading state
- API error state
- Search query
- Maximum price
- Maximum mileage
- Minimum year
- Selected fuel
- Available fuels

The provider exposes getters to the UI and automatically notifies listeners whenever the state changes.

This allows the vehicle catalogue interface to react immediately when users modify filters.

---

## 📦 Vehicle Model

The `Vehicle` model provides a strongly typed representation of API data.

```dart
class Vehicle {
  final int id;
  final String title;
  final double price;
  final int year;
  final int mileage;
  final String category;
  final String fuel;
  final String? description;
  final String? options;
  final List<String> imagesUrl;
}
```

The model uses:

```dart
Vehicle.fromJson(...)
```

to transform the API response into a Dart object.

This provides a clean separation between the remote JSON representation and the application's internal data model.

---

## 🔗 API Data Mapping

The application maps backend field names to Dart properties.

For example:

```text
API                         Flutter
────────────────────────────────────────
id                          id
titre                       title
prix                        price
annee                       year
kilometrage                 mileage
categorie.libelle           category
carburant.libelle           fuel
description                 description
options                     options
vehicule_images              imagesUrl
```

This mapping allows the Flutter interface to work with meaningful Dart property names while preserving compatibility with the Symfony backend data structure.

---

## 🖼️ Remote Images

Vehicle images are generated from the image information returned by the API.

The application constructs URLs using the backend vehicle image directory:

```text
/images/vehicules/{image_name}
```

This means that vehicle images remain managed by the backend application rather than being packaged directly into the Flutter application.

---

## 💰 Price Formatting

The project includes a small formatting utility:

```text
lib/utils/formatters.dart
```

Prices are converted into a human-readable format.

For example:

```text
15000
```

becomes:

```text
15 000 €
```

The formatting logic is implemented using a Dart string extension and a regular expression that inserts thousands separators.

---

# 🛠️ Technologies

## Core

| Technology | Purpose                          |
| ---------- | -------------------------------- |
| Dart       | Application programming language |
| Flutter    | Cross-platform UI framework      |
| Material 3 | User interface components        |

## Packages

| Package           |  Version | Purpose                          |
| ----------------- | -------: | -------------------------------- |
| `http`            | `^1.6.0` | REST API communication           |
| `provider`        | `^6.1.2` | State management                 |
| `cupertino_icons` | `^1.0.8` | iOS-style icons                  |
| `flutter_lints`   | `^6.0.0` | Static analysis and code quality |

The current `pubspec.yaml` specifies Dart SDK `^3.13.0`.

---

# 🔧 Requirements

To develop and run the project, install:

- Flutter SDK
- Dart SDK
- Android Studio or another Android development environment
- Xcode for iOS development on macOS
- An Android or iOS emulator/device
- Internet access to the Vincent Parrot Garage API

Check the local Flutter installation with:

```bash
flutter doctor
```

---

# 🚀 Installation

Clone the repository:

```bash
git clone https://github.com/Techni-Dan/VParrotMobAPP.git
```

Enter the project directory:

```bash
cd VParrotMobAPP
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

To see the available connected devices:

```bash
flutter devices
```

---

# 🧪 Static Analysis

Run Flutter's analyzer with:

```bash
flutter analyze
```

The project includes Flutter's recommended linting configuration through:

```text
analysis_options.yaml
```

---

# 🧪 Testing

Run the Flutter test suite with:

```bash
flutter test
```

The repository contains a `test` directory, allowing automated tests to be added and maintained alongside the application.

---

# 📱 Supported Platforms

The repository currently contains platform-specific projects for:

- Android
- iOS
- Linux
- macOS
- Windows
- Web

The application is primarily designed as a mobile application, with Flutter providing the underlying cross-platform capability.

---

# 🔐 API and Production Considerations

The current implementation uses the following backend address:

```text
http://vparrotwebapp.technidan.com
```

For a production deployment, the API should preferably be served through HTTPS:

```text
https://vparrotwebapp.technidan.com
```

Using HTTPS is particularly important because the application transmits customer information through the contact endpoint, including:

- Name
- First name
- Email
- Telephone number
- Message

A production version should therefore ensure that all API communication is encrypted.

The API base URL should also ideally be moved into an application configuration layer instead of being hard-coded inside the provider.

---

# 🧩 Possible Future Improvements

The current application provides the essential functionality of a vehicle catalogue and enquiry application. Several improvements could make the architecture more scalable and production-ready.

### API configuration

Instead of hard-coding:

```dart
http://vparrotwebapp.technidan.com
```

the API base URL could be defined through environment-specific configuration.

For example:

```text
Development
    ↓
development API

Staging
    ↓
staging API

Production
    ↓
production API
```

---

### HTTPS

All production API requests should use HTTPS.

---

### Repository layer

The current application places HTTP requests directly inside `VehicleProvider`.

A larger application could introduce:

```text
API Client
    ↓
Repository
    ↓
Provider
    ↓
UI
```

This would make the application easier to test and maintain.

---

### Error handling

The current provider distinguishes between successful responses and failed requests.

A future version could provide more detailed error handling for:

- Network timeout
- No internet connection
- Server unavailable
- HTTP 400 errors
- HTTP 401 errors
- HTTP 404 errors
- HTTP 500 errors
- Invalid JSON responses

---

### Pagination

If the vehicle inventory becomes large, pagination could be implemented instead of downloading the complete catalogue in a single request.

---

### Server-side filtering

The current implementation retrieves the vehicle catalogue and applies filters locally.

For a larger inventory, filtering could be moved to the API:

```http
GET /api/vehicules?maxPrice=20000&fuel=Diesel&minYear=2020
```

This would reduce network traffic and client-side processing.

---

### Image caching

Remote vehicle images could be cached locally to improve scrolling performance and reduce repeated network requests.

---

### Authentication

If future functionality requires customer accounts, authentication could be introduced using secure API tokens or another appropriate authentication mechanism.

---

# 🎯 Project Goals

The application demonstrates several important aspects of modern mobile development:

- Flutter application development
- Dart object-oriented programming
- REST API consumption
- JSON decoding
- Strongly typed data models
- State management with Provider
- Reactive UI updates
- Form validation
- Asynchronous programming
- Remote image loading
- Client-side filtering
- Cross-platform application development
- Integration between a Flutter frontend and Symfony backend

It also demonstrates how a mobile client can consume an existing PHP/Symfony backend rather than maintaining an independent mobile database.

---

# 🔗 Related Backend Project

The mobile application is designed to work with the **Vincent Parrot Garage Symfony backend/API**.

The backend provides:

- Vehicle catalogue data
- Vehicle categories
- Fuel information
- Vehicle images
- Contact/enquiry processing
- REST API endpoints consumed by the Flutter application

This creates a complete application architecture:

```text
                    V. PARROT GARAGE
                           │
             ┌─────────────┴─────────────┐
             │                           │
             ▼                           ▼
       Symfony Backend              Flutter Mobile App
       PHP / MySQL                  Dart / Flutter
             │                           │
             │       REST API            │
             └───────────────────────────┘
```


---

# 👨‍💻 Author

Developed by **Daniel Ianos — TECHNI DAN**

Web & Mobile Application Developer

### Technologies

```text
PHP
Symfony
MySQL
Dart
Flutter
JavaScript
HTML5
CSS3
Bootstrap
REST APIs
```
---

# 📄 License

This project is intended as a development and portfolio project.

Please refer to the repository for the applicable licensing information.

---

## 🔗 Repository

[GitHub — Techni-Dan/VParrotMobAPP](https://github.com/Techni-Dan/VParrotMobAPP)

---

## 📌 Project Status

The current repository contains the Flutter application source code and the corresponding platform projects. The GitHub repository currently has a minimal default README and one commit, so replacing the existing README with project-specific documentation would significantly improve its presentation and explain the actual application architecture and functionality.


A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
