# Personal Finance Companion Mobile App

A comprehensive personal finance tracking application built with Flutter that helps users manage their daily money habits, track transactions, monitor savings goals, and gain valuable insights into their spending patterns.

## 📱 Features

### 🏠 Home Dashboard
- **Financial Overview**: Quick view of current balance, total income, and total expenses
- **Visual Charts**: Weekly spending trends with interactive line charts
- **Savings Progress**: Overall savings goal progress with visual indicators
- **Recent Transactions**: Quick access to the latest 5 transactions
- **Quick Actions**: Easy navigation to add transactions, view insights, manage goals, and see all transactions

### 💰 Transaction Management
- **Complete CRUD Operations**: Add, edit, view, and delete transactions
- **Smart Categorization**: Pre-defined categories for income and expenses
- **Advanced Search & Filtering**: Search by description or filter by type
- **Date Management**: Flexible date selection for transactions
- **Real-time Updates**: Instant balance calculations as transactions are added/modified

### 🎯 Savings Goals
- **Goal Creation**: Set multiple savings goals with target amounts and deadlines
- **Progress Tracking**: Visual progress indicators with percentage completion
- **Deadline Alerts**: Automatic notifications for goals approaching deadlines
- **Fund Management**: Add funds to existing goals
- **Goal Status**: Active/inactive goal management

### 📊 Insights & Analytics
- **Spending Analysis**: Category-wise spending breakdown with pie charts
- **Trend Analysis**: Weekly and monthly spending trends
- **Key Insights**: Highest spending categories, transaction counts, monthly comparisons
- **Period Selection**: Analyze data by week, month, or year
- **Visual Reports**: Interactive charts and graphs for better understanding

## 🛠 Technical Architecture

### Project Structure
```
lib/
├── constants/           # App constants and configurations
├── models/             # Data models (Transaction, SavingsGoal)
├── providers/          # State management with Provider pattern
├── services/           # Database and API services
├── screens/            # UI screens
├── utils/              # Utility functions
└── widgets/           # Reusable UI components
```

### Technology Stack
- **Framework**: Flutter 3.9.2+
- **State Management**: Provider pattern
- **Database**: SQLite (via sqflite package)
- **Charts**: fl_chart for interactive visualizations
- **Navigation**: Custom bottom navigation with IndexedStack
- **Styling**: Google Fonts (Poppins) + Material Design 3
- **Icons**: Font Awesome for rich iconography

### Data Models
- **Transaction**: Amount, type, category, date, description
- **SavingsGoal**: Name, target amount, current amount, target date, description

### State Management
- **TransactionProvider**: Manages transaction state and operations
- **SavingsGoalProvider**: Manages savings goals state and operations
- **Provider Pattern**: Reactive state management with proper separation of concerns

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.9.2 or higher
- Dart SDK compatible with Flutter version
- Android Studio / VS Code with Flutter extensions
- Android SDK / Xcode (for mobile development)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd personal_finance_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Build for Production

**Android APK:**
```bash
flutter build apk --release
```

**iOS Build:**
```bash
flutter build ios --release
```

## 📱 App Screens

### 1. Home Dashboard
- Welcome message with time-based greeting
- Balance overview card with income/expense breakdown
- Interactive weekly spending chart
- Savings progress overview
- Recent transactions list
- Quick action buttons

### 2. Transactions Screen
- Complete transaction list with search and filtering
- Add new transactions via floating action button
- Edit/delete options for each transaction
- Type-based filtering (Income/Expense)
- Category-based organization

### 3. Add/Edit Transaction
- Transaction type selector (Income/Expense)
- Amount input with currency formatting
- Category selection (dynamic based on type)
- Date picker with calendar interface
- Description field for notes

### 4. Goals Screen
- Active goals overview with progress indicators
- Goal creation and management
- Deadline alerts for approaching targets
- Add funds functionality
- Goal status management

### 5. Add/Edit Goal
- Goal name and description
- Target and current amount inputs
- Target date selection
- Active/inactive toggle
- Validation and error handling

### 6. Insights Screen
- Period-based analysis (Week/Month/Year)
- Category spending pie charts
- Weekly spending bar charts
- Key insights summary
- Monthly trend comparisons

## 🎨 UI/UX Features

### Design Principles
- **Material Design 3**: Modern, clean interface following Google's design guidelines
- **Consistent Theming**: Unified color scheme and typography
- **Responsive Layout**: Adapts to different screen sizes
- **Touch-Friendly**: Optimized for mobile interactions

### User Experience
- **Intuitive Navigation**: Bottom navigation with clear visual feedback
- **Smooth Animations**: Subtle transitions and micro-interactions
- **Empty States**: Helpful guidance when no data is available
- **Error Handling**: Clear error messages and recovery options
- **Loading States**: Visual feedback during data operations

## 🔧 Development Guidelines

### Code Organization
- **Feature-Based Structure**: Related functionality grouped together
- **Separation of Concerns**: Clear distinction between UI, logic, and data
- **Reusable Components**: Modular widgets for consistency
- **Constants Management**: Centralized configuration

### Best Practices
- **State Management**: Reactive updates with Provider pattern
- **Error Handling**: Comprehensive try-catch blocks with user feedback
- **Performance**: Efficient widget rebuilding and data operations
- **Testing**: Unit tests for business logic and widget tests for UI

## 📊 Key Features Demonstration

### Transaction Flow
1. User taps "+" button on home screen or transactions screen
2. Selects transaction type (Income/Expense)
3. Enters amount, selects category, chooses date
4. Adds description and saves
5. Transaction appears in list with real-time balance update

### Goal Management
1. Navigate to Goals screen
2. Tap "+" to create new goal
3. Set goal details (name, target amount, deadline)
4. Track progress with visual indicators
5. Add funds as savings accumulate

### Insights Generation
1. Navigate to Insights screen
2. Select analysis period
3. View category breakdown charts
4. Analyze spending trends
5. Review key financial insights

## 🧪 Testing

### Running Tests
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/widget_test.dart

# Generate test coverage report
flutter test --coverage
```

## 📦 Dependencies

### Core Dependencies
- `flutter`: Flutter SDK
- `provider`: State management
- `sqflite`: Local database
- `fl_chart`: Interactive charts
- `intl`: Date formatting
- `google_fonts`: Typography
- `font_awesome_flutter`: Icons
- `uuid`: Unique ID generation
- `shared_preferences`: Settings storage

### Development Dependencies
- `flutter_test`: Testing framework
- `flutter_lints`: Code quality rules

## 🔮 Future Enhancements

### Planned Features
- **Dark Mode**: Theme switching support
- **Notifications**: Transaction reminders and goal alerts
- **Data Export**: CSV/PDF export functionality
- **Biometric Security**: App lock with fingerprint/face ID
- **Multi-Currency**: Support for different currencies
- **Cloud Sync**: Data synchronization across devices
- **Budget Management**: Monthly budget setting and tracking
- **Recurring Transactions**: Automatic recurring income/expenses
- **Advanced Analytics**: AI-powered spending insights

---

**Built with ❤️ using Flutter**
