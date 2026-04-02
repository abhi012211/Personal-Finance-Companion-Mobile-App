# ZenPocket: Premium Personal Finance Companion

ZenPocket is a high-performance, minimalist personal finance application designed to turn raw data into meaningful financial stories. Built with **Flutter** and **Riverpod**, it focuses on a clutter-free "Zen" experience while providing powerful analytical tools.

> [!IMPORTANT]
> **ZenPocket - Persistent Accounting Edition:** This version of the app features a specialized "Sticky Balance" model where historical financial totals are preserved even if transaction records are deleted for cleanliness.

## 🚀 Key Features

### 1. Advanced Transaction tracking 📂
- **Full CRUD Support:** Add, View, Edit, and Delete transactions with a fluid, animated interface.
- **Interactive Search:** Real-time search by category or notes to find any record instantly.
- **Type-based Filters:** Quickly slice through your data using 'Income' and 'Expense' filter chips.
- **Native Swipe-to-Delete:** Manage your history effortlessly with intuitive swipe gestures.

### 2. Intelligent Insights & Data Storytelling 📊
- **Interactive Charting:** Dynamic, interactive pie charts and spending trend lines powered by `fl_chart`.
- **Category Breakdowns:** Visual progress bars for spending by category, highlighting where your money goes.
- **Staggered Animations:** A premium UI experience with sequential fade-in and slide-up animations for all data lists.

### 3. Rewards, Goals & Discipline 🏆
- **Custom Savings Target:** Set and update your monthly savings goal directly on the Goals tab.
- **Discipline Streak:** A real-time tracker that counts consecutive days without an expense, gamifying your financial consistency.
- **Smart Spending Alerts:** Automatically warns you if your monthly expenses exceed 80% of your income.
- **Interactive Challenges:** Participate in "No Spend Weeks" and "Budget Warrior" category tracking.

### 4. Data Freedom & Security 🔐
- **Real-World CSV Export:** Export your entire financial history to a CSV file and share it natively.
- **Biometric Lock:** Secure your sensitive financial data with Fingerprint or Face ID authentication.
- **Offline-First:** All data is stored locally on your device using **Isar**, ensuring total privacy and lightning-fast performance without an internet connection.

---

## 🛠️ Tech Stack & Architecture

- **Framework:** [Flutter](https://flutter.dev) (v3.0+)
- **State Management:** [Riverpod](https://riverpod.dev) & [Hooks](https://pub.dev/packages/flutter_hooks)
- **Local Database:** [Isar](https://isar.dev) (High-performance NoSQL)
- **Icons:** [Lucide Icons](https://lucideicons.com)
- **Typography:** [Google Fonts (Inter)](https://fonts.google.com/specimen/Inter)
- **Animations:** [TweenAnimationBuilders](https://api.flutter.dev/flutter/widgets/TweenAnimationBuilder-class.html) for custom staggering effects.

---

## 📦 Setup & Installation

### Prerequisites
- Flutter SDK (v3.24 or higher recommended)
- Dart SDK
- Android Studio / VS Code with Flutter extension
- An emulator or physical device

### Installation Steps

1. **Clone the repository:**
   ```bash
   git clone https://github.com/abhi012211/Personal-Finance-Companion-Mobile-App.git
   cd Personal-Finance-Companion-Mobile-App
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Generate Isar schemas:**
   The project uses code generation for the database. Run the following command:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the application:**
   ```bash
   flutter run
   ```

---

## 🧐 Assumptions & Design Decisions

### ⚓ Persistent Accounting Model
- **The Design:** Per user requirements, ZenPocket uses a **Persistent Accounting** model. This means that deleting a transaction record from the history list **does not** undo its impact on the Total Balance. 
- **Rationale:** This allows users to "clean up" their history list for specialized tracking without losing their overall financial "watermark."

### 📅 Initial Seeding
- On the first run, the app automatically "seeds" the persistent totals (Balance, Income, Expenses) by calculating the sum of any existing transactions. Once this initial sync is done, the Persistent Accounting logic takes over.

### 🎨 Theme & Accessibility
- The app defaults to **Dark Mode** for a premium "Zen" feel.
- High-contrast colors are used for transactional feedback (**Green** for success/income, **Red** for error/expense).

---

## 📂 Project Structure

```text
lib/
├── core/               # Shared logic, themes, and database services
│   ├── database/       # Isar service & schemas
│   ├── providers/      # Global database & biometric providers
│   ├── services/       # Export(CSV) and Biometric services
│   └── theme/          # App colors and Typography definitions
├── features/           # Feature-based architecture
│   ├── dashboard/      # HomeScreen, Summary providers, and Navigation
│   ├── goals/          # Savings goals, Streaks, and Challenges
│   ├── insights/       # Interactive charts and breakdowns
│   ├── transactions/   # CRUD, History, Search, and Sheets
│   └── settings/       # Profile management and Preferences
└── main.dart           # App entry point & initialization
```

---

*ZenPocket - Master your money, find your Zen.*
