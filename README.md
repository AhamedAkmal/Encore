# Encore – Entertainment and Lifestyle Journal

**Module:** CI6330 Mobile Application Development  
**Student:** Ahamed Akmal  
**Student ID:** E184984 / K2635774
**Domain:** 4 – Entertainment and Lifestyle  

## Overview
Encore is a personal entertainment and lifestyle journal built with Flutter. It allows users to record, organise, track, rate, and review their entertainment experiences including movies, series, music, concerts, games, books, podcasts, hobbies, and social activities.

The application features a robust offline-first architecture, allowing users to log activities without an internet connection and synchronise data automatically when connectivity is restored.

## Tech Stack
- **Framework:** Flutter 3.50.3
- **Language:** Dart 3.14.3
- **State Management:** Riverpod 3.5.0 (NotifierProvider)
- **Navigation:** GoRouter (Declarative Routing)
- **Backend:** Node.js / Express (Planned for Module 02)
- **Database:** SQLite (Local) + Remote DB (Planned)
- **Architecture:** Feature-First Clean Architecture

## Project Structure
The project follows a scalable feature-first architecture to ensure separation of concerns:

```text
lib/
├── core/               # App-wide constants, theme, utils, errors, reusable widgets
├── features/           # Feature modules (auth, dashboard, categories, experiences, etc.)
│   ├── authentication/
│   ├── categories/
│   ├── dashboard/
│   ├── experiences/
│   ├── reviews/
│   ├── sessions/
│   └── synchronisation/
├── routing/            # Centralized GoRouter configuration
├── shared/             # Cross-feature shared code
└── main.dart           # Application entry point
