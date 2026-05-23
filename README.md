# Aura — Apple-Centric Personal Finance App

Aura is a comprehensive personal finance SaaS application designed for macOS. Inspired by Apple’s product design philosophy, it is minimal, privacy-first, intuitive, and deeply integrated.

![Aura App Logo](icon.png)

## Features

1. **Dashboard & Financial Health Score**: A sleek circular ring UI (modeled after Apple Fitness rings) visualizing budget utilization, savings rate, and investment target.
2. **Envelope Budgeting**: Gamified touching/clicking controls to adjust envelope budgets dynamically.
3. **Subscription Management**: Detects recurring fees and provides a 1-click mock "Pause" / "Cancel" subscription flow.
4. **Aura AI Coach**: Simulated local Edge AI (like Apple Intelligence) that provides actionable natural language insights on spending habits.
5. **App Store Paywall**: A gorgeous metallic StoreKit 2 premium subscription interface that updates keychain states on purchase.

## Architecture

- **Frontend**: macOS Native SwiftUI app using a standard multi-column sidebar split view, local keychain authentication, and persistent data structures.
- **Backend**: Node.js Express server providing transaction syncing and mock AI coaches.

---

## Getting Started

### 1. Build and Launch the macOS Application

We provide automated packaging scripts. To compile and run Aura on macOS:

```bash
# 1. Compile the app and package it into Aura.app
./build_app.sh

# 2. Launch the application
open Aura.app
```

*Note: The script automatically handles code-signing locally, allowing the binary to execute without Gatekeeper security warnings.*

### 2. Run the Sync Backend (Optional)

To start the local Node sync server:

```bash
# 1. Navigate to the backend directory
cd backend

# 2. Install dependencies
npm install

# 3. Start the Express API server
npm start
```

The mock bank sync server runs at `http://localhost:5050` and provides API outputs for synchronization, subscriptions, and AI feedback.
