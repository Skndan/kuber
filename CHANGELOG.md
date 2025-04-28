# Changelog

### Version 15.0.0
- **GitHub Username:** balajimalathi
- **Date:** Mon Apr 28, 2025

#### Added
- **Alert Column in Budgets:** Introduced an optional `alert` column in the `Budgets` table to allow users to set alerts for budget thresholds.
- **BudgetCard Enhancements:** Added new features to the `BudgetCard` including a gradient border and a new layout to display budget details with categories.
- **Category Selection:** Implemented a feature to select and manage categories within budgets, allowing users to allocate budget amounts to specific categories.
- **Month Navigation Widget:** Added `BudgetMonthNavigator` to facilitate navigation between months in the budget view.
- **Stack Widget:** Created a `WidgetStack` for displaying stacked category icons on budget cards.
- **Enhanced Bottom Sheet:** Introduced a new bottom sheet for managing category budgets, featuring a draggable handle and scrollable content.
- **SVG Illustration:** Added new SVG illustration (`goal.svg`) for enhanced visual representation in empty states.
- **DevTools Configuration:** Added `devtools_options.yaml` for configuration of Dart & Flutter DevTools settings.

#### Changed
- **Database Schema:** Updated the database schema version from 14 to 15 to accommodate the new `alert` column in the budgets table.
- **Budget Form:** Modified the `BudgetForm` to include a slider for setting alert percentages, enhancing user control over budget alerts.
- **Budget Service Logic:** Refined the logic for retrieving and managing user budgets, including integration with category budgets for more comprehensive budget management.
- **ViewModel Enhancements:** Updated `BudgetViewModel` to handle new features such as category selection and budget period management.

#### Fixed
- **General Code Improvements:** Various code refinements for improved readability and maintainability, ensuring a smoother user experience.

This release introduces significant enhancements to budget management by allowing users to set alerts and allocate budgets to specific categories, along with UI improvements for a more engaging user experience.

### Version 15.0.0
- **GitHub Username:** balajimalathi
- **Date:** Mon Apr 28, 2025

#### Added
- **Alert Column in Budgets:** Introduced an optional `alert` column to the `Budgets` table to allow users to set alerts for budget thresholds.
- **BudgetCard Enhancements:** Added new features to the `BudgetCard` including a gradient border and a new layout to display budget details with categories.
- **Category Selection:** Implemented a feature to select and manage categories within budgets, allowing users to allocate budget amounts to specific categories.
- **Month Navigation Widget:** Added `BudgetMonthNavigator` to facilitate navigation between months in the budget view.
- **Stack Widget:** Created a `WidgetStack` for displaying stacked category icons on budget cards.
- **Enhanced Bottom Sheet:** Introduced a new bottom sheet for managing category budgets, featuring a draggable handle and scrollable content.
- **SVG Illustration:** Added new SVG illustration (`goal.svg`) for enhanced visual representation in empty states.
- **DevTools Configuration:** Added `devtools_options.yaml` for configuration of Dart & Flutter DevTools settings.

#### Changed
- **Database Schema:** Updated the database schema version from 14 to 15 to accommodate the new `alert` column in the budgets table.
- **Budget Form:** Modified the `BudgetForm` to include a slider for setting alert percentages, enhancing user control over budget alerts.
- **Budget Service Logic:** Refined the logic for retrieving and managing user budgets, including integration with category budgets for more comprehensive budget management.
- **ViewModel Enhancements:** Updated `BudgetViewModel` to handle new features such as category selection and budget period management.

#### Fixed
- **General Code Improvements:** Various code refinements for improved readability and maintainability, ensuring a smoother user experience.

This release introduces significant enhancements to budget management by allowing users to set alerts and allocate budgets to specific categories, along with UI improvements for a more engaging user experience.

### Version Number: Not specified
- **GitHub Username:** balajimalathi
- **Date:** Mon Apr 28, 2025

#### Added
- **New SVG Illustration:** Introduced a new SVG file (`goal.svg`) under `assets/svg/illustrations/`. This illustration is intended for visual enhancements in the Kuber application, which is an expense manager designed for Indian customers.
- **DevTools Configuration File:** Added a new `devtools_options.yaml` file to store settings for Dart & Flutter DevTools. This file includes a description and a link to documentation for configuring extension enablement states.

These additions aim to enhance the visual appeal and configuration flexibility of the Kuber application, contributing to an improved user experience and developer tool integration.

### Version 10.0.0  
**GitHub Username:** balajimalathi  
**Date:** Fri Apr 25, 2025  

#### Added  
- **Transaction Management:**
  - Introduced `TransactionDao` in `lib/product/db/dao/transactions.dao.dart` for handling CRUD operations on transactions.
  - Added `Transactions` table in `lib/product/db/tables/transactions.dart` for storing transaction details, including fields for amount, description, account, category, and more.
  - Implemented `TransactionView`, `TransactionForm`, and `TransactionTile` to facilitate transaction viewing, creation, and display in the UI.
  - Introduced `TransactionViewModel` to manage transaction-related logic and data handling.
  - Integrated transaction filtering and category selection in the `TransactionView`.
  - Added a new `TransactionView` to the bottom navigation in `lib/view/root.view.dart`.

- **UI Enhancements:**
  - Added a `TextButtonTheme` for consistent button styles across the app.
  - Enhanced `OutlinedButtonTheme` and `ElevatedButtonTheme` with new text styles and minimum size configurations.
  - Improved category view item spacing and added border radius for better visual design in `lib/view/category/category.view.dart`.

- **Currency Formatting:**
  - Added `IndianCurrencyFormat2` extension on `double` for consistent currency formatting in Indian style.

#### Changed  
- **Keypad Layout:**
  - Updated `_KeypadState` in `lib/product/components/ui/keypad.dart` to utilize `Expanded` for better layout handling.
  
- **Database Schema:**
  - Updated `AppDatabase` schema version to 10 to accommodate new transactions table.

- **Form Handling:**
  - Modified account submission logic in `AccountViewModel` to refresh account list post-submission.

#### Fixed  
- **Currency Conversion:**
  - Corrected output formatting in `getCurrencyInWords` function to include "Rupees" appropriately.

This update introduces significant enhancements to the transaction management capabilities of the Kuber app, with comprehensive features for managing, viewing, and interacting with transaction data. The UI has been improved for better user experience, and currency formatting has been refined for accurate financial representation.