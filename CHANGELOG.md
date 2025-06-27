# Changelog

### Version 1.3.7
**GitHub Username:** balajimalathi  
**Date:** Fri Jun 27, 2025

#### Added
- Introduced new product flavors `dev` and `prod` in `android/app/build.gradle.kts` for differentiated build configurations.
- Added a new `google-services.json` for the `dev` flavor to support Firebase features in development.
- Updated the `README.md` with instructions for building the app in production and development modes.

#### Changed
- Modified `AndroidManifest.xml` to utilize a string resource for the application label, enhancing localization support.
- Restored the `_initializeTalsec` function call in `main.dart` to enable security features.
- Adjusted `main.dart` to use `runZonedGuarded` for capturing and handling errors, improving application stability.
- Updated various dependencies in `pubspec.lock` to their latest versions for better performance and security:
  - `_flutterfire_internals` to 1.3.56
  - `connectivity_plus` to 6.1.4
  - `device_info_plus` to 11.5.0
  - `firebase_core` to 3.14.0
  - `firebase_crashlytics` to 4.3.7
  - `provider` to 6.1.5
  - `toastification` to 3.0.3
  - `flutter_markdown` to 0.7.7+1

#### Removed
- Removed unused dependencies `blur`, `confetti`, `flame`, and `ordered_set` from `pubspec.yaml` to streamline the project.
- Commented-out sections of the `pubspec.yaml` related to the `workmanager` package.

#### Fixed
- Corrected the Firebase Crashlytics setup in `main.dart` to ensure error reporting is fully operational.

### Version 1.3.6
**GitHub Username:** balajimalathi  
**Date:** Thu Jun 26, 2025

#### Added
- Integrated `freerasp` package (version 7.1.0) to enhance security and app resilience.
- Added Talsec security initialization in `main.dart` to configure anti-tampering measures and malware detection.

#### Changed
- Updated `.gitignore` to exclude Java KeyStore files (`*.jks`) for better security practices.
- Modified the `android/app/build.gradle.kts` to include a release signing configuration using environment variables for keystore details.
- Upgraded Kotlin plugin version in `android/settings.gradle.kts` from 1.8.22 to 2.2.0, ensuring compatibility with the latest features and improvements.
- Updated `supabaseUrl` and `supabaseAnonKey` in `lib/env/prod_env.dart` for enhanced backend integration.
- Adjusted `main.dart` to restore Firebase Crashlytics error handling for capturing both Flutter and asynchronous errors.
- Altered `MarkApp` debug mode banner setting to be conditional on the `kDebugMode` flag for better development environment management.

#### Removed
- Comments related to Firebase Crashlytics setup in `main.dart`, which were previously commented out, are now activated for error tracking.

#### Security
- Introduced measures against app tampering and unauthorized modifications using Talsec configurations.
- Utilized `freerasp` package to incorporate runtime application self-protection (RASP) capabilities.

**Note:** This release focuses on enhancing application security and maintaining up-to-date dependencies for improved app stability and performance.

### Version 1.3.6
**GitHub Username:** balajimalathi  
**Date:** Thu Jun 26, 2025

#### Added
- Integrated `freerasp` package (version 7.1.0) to enhance security and app resilience.
- Added Talsec security initialization in `main.dart` to configure anti-tampering measures and malware detection.

#### Changed
- Updated `.gitignore` to exclude Java KeyStore files (`*.jks`) for better security practices.
- Modified the `android/app/build.gradle.kts` to include a release signing configuration using environment variables for keystore details.
- Upgraded Kotlin plugin version in `android/settings.gradle.kts` from 1.8.22 to 2.2.0, ensuring compatibility with the latest features and improvements.
- Updated `supabaseUrl` and `supabaseAnonKey` in `lib/env/prod_env.dart` for enhanced backend integration.
- Adjusted `main.dart` to restore Firebase Crashlytics error handling for capturing both Flutter and asynchronous errors.
- Altered `MarkApp` debug mode banner setting to be conditional on the `kDebugMode` flag for better development environment management.

#### Removed
- Comments related to Firebase Crashlytics setup in `main.dart`, which were previously commented out, are now activated for error tracking.

#### Security
- Introduced measures against app tampering and unauthorized modifications using Talsec configurations.
- Utilized `freerasp` package to incorporate runtime application self-protection (RASP) capabilities.

**Note:** This release focuses on enhancing application security and maintaining up-to-date dependencies for improved app stability and performance.

### Version 1.3.5
**GitHub Username:** balajimalathi  
**Date:** Thu Jun 26, 2025

#### Changed
- Modified the budget filter logic in `BudgetService` to include transactions on the start and end dates, improving budget date range handling.
- Adjusted padding in `BudgetView` for better layout consistency.
- Updated `AccountCallout` to use a generic `Widget` instead of `CalloutBox` for flexibility.
- Included `splash.view.dart` import in `HomeView` for streamlined navigation.
- Changed `CardViewModel` to filter transactions by category type, enhancing transaction categorization.
- Refined `TransactionForm` titles for better user guidance during category selection.

#### Removed
- Eliminated redundant UPI payment and reminder questions from the `QuestionViewModel` onboarding sequence for a more concise user experience.
- Removed unused import of `context_extension.dart` in `BudgetView`.

**Note:** This update focuses on refining budget management and user interface elements to enhance usability and maintain a streamlined onboarding process.

### Version 1.3.4
**GitHub Username:** balajimalathi  
**Date:** Thu Jun 26, 2025

#### Added
- Added `AccountCallout`, `BudgetCallout`, and `RecentTransaction` widgets to improve home page functionality.
- Introduced `ResponsiveBuilder` for better layout management across different devices.
- Added `mockito` as a new development dependency for testing purposes.
- Created new assets for light and dark theme charts (`dark-bar.png`, `dark-pie.png`, `light-bar.png`, `light-pie.png`).
- Added `DeviceInfo` class for structured device information handling.
- New extensions added for string manipulation including `toCapitalize`.

#### Changed
- Refactored home page layout to integrate new widgets and improve user experience.
- Updated various UI elements for consistency and improved user interaction, such as `CalloutBox` alignment and `CardWidget` design.
- Modified `toMap` and `toJson` methods across various schema classes for better data management.
- Replaced `LayoutBuilder` with `ResponsiveBuilder` in the main app structure for responsive design.
- Updated the theme indication from dark/light mode to use context-based checks.

#### Fixed
- Corrected `CategoryCollectionView` to display a progress indicator and update text for clarity.
- Fixed string capitalization in transaction forms for improved readability.
- Addressed layout inconsistencies in `UserView` and `ProfileView` with better alignment and spacing.

#### Removed
- Removed SMS permissions and related receiver components from the Android manifest for privacy enhancement.
- Deprecated unused UAT environment file in favor of the production environment setup.

#### Security
- Removed sensitive SMS permissions from Android manifest to enhance user privacy.
- Updated Supabase credentials and environment configurations for secure backend operations.

**Note:** This release focuses on enhancing the user interface, improving the app's responsiveness, and ensuring secure and efficient data handling.

### Version 1.3.4
**GitHub Username:** balajimalathi  
**Date:** Mon Jun 16, 2025  

#### Changed
- Unified color scheme across the application by replacing `colorScheme.onPrimaryFixed` with `colorScheme.secondaryContainer` for consistent UI theming.
- Updated the `CalloutType` from `error` to `warning` to better represent informational messages in the home view.
- Modified `BottomNavigationBar` settings to change the `selectedItemColor` to `primary` and `unselectedItemColor` to a lighter shade of `primary` for improved visibility.
- Adjusted `supabaseUrl` and `supabaseAnonKey` in `DevEnvironment` for updated Supabase integration.
- Refactored user ID handling by changing data type conversions from `int.parse()` to `getInt()` for improved data handling.

#### Added
- Introduced a `DeviceInfo` class for structured device information management, enhancing device-related operations.
- Added `suid` as a new preference key in `Pref` enum for unique identifier management.
- Implemented `supaWebClientId` for Supabase web client identification in `AppEnvironment`.

#### Fixed
- Corrected device ID retrieval in splash view model to ensure proper user identification during app initialization.
- Fixed potential error handling in `DeviceInfoService` by structuring device information retrieval into a consistent `DeviceInfo` object.

#### Security
- Enhanced security by updating Supabase credentials and usage patterns.

**Note:** This release focuses on enhancing UI consistency, improving user identification processes, and updating backend integration for a more robust user experience.

### Version 1.3.3
**GitHub Username:** balajimalathi  
**Date:** Sun Jun 01, 2025

#### Added
- Introduced `StackedBar` widget to display data in a stacked bar format, enhancing the visual representation of budget allocations.
- Added new navigation route `accountForm` to facilitate account management.
- Included a `CalloutBox` feature with customizable icons for improved user guidance within the home view.
- Implemented a new GitHub Actions workflow `android_llama.yml` for building and uploading the Android ARM64 version of `llama.cpp`.

#### Changed
- Modified `CalloutBox` to support an optional `icon` parameter for more flexible UI customization.
- Updated `borderRadius` in `CalloutBox` and adjusted padding and color opacity for improved UI consistency.
- Enhanced the `HomeView` to include new callout messages and interactive elements for setting budget limits and adding accounts.
- Adjusted `BottomNavigationBar` settings to show labels for both selected and unselected items, and updated the color scheme for better visual feedback.

#### Fixed
- Resolved the padding issue in `CardWidget` by adjusting horizontal padding for better alignment.

### Version 1.3.2
**GitHub Username:** balajimalathi  
**Date:** May 15, 2025

#### Changed
- Updated the GitHub Actions workflow for Android ARM64, altering the branch trigger to the `dev` branch to better align with development workflows.

### Version 1.2.2
**GitHub Username:** balajimalathi  
**Date:** May 15, 2025

#### Added
- Introduced `CategoryCollectionView` for enhanced user onboarding experience.
- Added `updateUserBudget` function in `budget.service.dart` for managing budget updates.
- Integrated `solar_icons` package for improved iconography.

#### Changed
- Enhanced theme-based visual clarity in `transaction.form.dart`.
- Refactored transaction form initialization for editing capabilities.
- Improved notification permission requests and typography settings.

#### Removed
- Removed `sync_worker.dart` and related dependencies, streamlining the codebase.

#### Fixed
- Added error handling in `notification.service.dart`.
- Resolved styling discrepancies in transaction forms.
- Fixed sorting and filtering logic in `transaction.view.dart` and corrected transaction color identification.

**Note:** This release focuses on UI improvements, transaction edit functionalities, and codebase optimization for an enhanced user experience.

### Version 1.2.0  
**GitHub Username:** balajimalathi  
**Date:** May 15, 2025  

#### Changed  
- Updated the GitHub Actions workflow file `android_llama.yml` to improve the build process for the Android application.  

#### Added  
- A new step in the workflow to clone the `llama.cpp` repository from GitHub. This ensures that the latest version of the `llama.cpp` code is used during the build process.  
- Commands to create a directory `build-android` within the cloned `llama.cpp` directory before proceeding with the build steps.

#### Removed  
- The `download-artifact` job and its associated steps, which were responsible for downloading the `libllama.so` artifact and listing downloaded files. This step has been deemed unnecessary after restructuring the workflow.  

This version adheres to semantic versioning principles. The changes aim to streamline the workflow by integrating the `llama.cpp` repository directly into the build process, removing redundant steps, and ensuring the latest code is always used.

### Version 1.2.0

**GitHub Username:** balajimalathi  
**Date:** Thu May 15, 2025

#### Changed
- Updated the GitHub Actions workflow for building Android ARM64 to include uploading of build artifacts.
- Changed the GitHub Actions `checkout` action from version `v3` to `v4`.
- Modified the GitHub Actions `upload-artifact` action from version `v3` to `v4`.
- Renamed the artifact name from `llama-android-arm64` to `libllama-android-arm64` for clarity.
- Configured the uploaded artifact `libllama.so` to have a retention period of 30 days.

#### Added
- Introduced a new job in the GitHub Actions workflow to download the `libllama.so` artifact.
- Added a step to list the downloaded files in the `download-artifact` job for verification purposes.

### Version 1.3.2

- **GitHub Username:** balajimalathi
- **Date:** May 15, 2025

#### Changed
- **Workflow Update:** The GitHub Actions workflow for building the Android ARM64 version of `llama.cpp` has been modified. The branch trigger has been changed from `main` to `dev`. This update alters the workflow's execution to occur on pushes to the `dev` branch, accommodating the development process more effectively.

**Version Number:** No version change specified  
**GitHub Username:** balajimalathi  
**Date:** May 15, 2025  

### Changed
- The file `android-llama.yml` has been renamed to `android_llama.yml` in the `.github/workflows` directory. This change is likely aimed at standardizing file naming conventions or improving compatibility.

### Version 1.2.0
**GitHub Username:** balajimalathi  
**Date:** Thu May 15, 2025

#### Added
- Introduced a new GitHub Actions workflow file named `android-llama.yml` to automate the build process for the llama.cpp project targeting Android ARM64 architecture.
  - The workflow triggers on pushes to the main branch and on pull requests.
  - Utilizes `ubuntu-latest` as the runner environment.
  - Sets up JDK 17 using `actions/setup-java@v3`.
  - Configures Android SDK with API level 33 and build-tools version 33.0.2.
  - Installs and caches Android NDK version 25.1.8937393.
  - Includes steps to configure and build the llama.cpp library using CMake for `arm64-v8a` architecture.
  - Uploads the resulting build artifacts (`libllama.so`) as a GitHub Actions artifact.

This release marks the addition of automated Android build support for the ARM64 architecture, simplifying the deployment process for developers and contributors.

### Version 1.2.2

**GitHub Username:** balajimalathi  
**Date:** Thu May 15, 2025

#### Added
- Introduced a new `CategoryCollectionView` for users to select categories they care about, enhancing the user onboarding experience.
- Added a new function `updateUserBudget` in `budget.service.dart` to manage budget updates when transactions are modified.
- Integrated the `solar_icons` package to enhance iconography in transaction forms.

#### Changed
- Enhanced the `transaction.form.dart` to dynamically adjust colors based on the theme (dark/light) for improved visual clarity.
- Refactored transaction form initialization to support editing existing transactions, allowing users to update transaction details seamlessly.
- Improved the notification permission request in `consent.service.dart` to initialize notifications only when permissions are granted.
- Updated typography settings in `typography.dart`, specifically adjusting the letter spacing for `labelSmall` for better text alignment.

#### Removed
- Removed `sync_worker.dart` and related `workmanager` dependencies from the project, streamlining the codebase and removing periodic background tasks.
- Deleted unnecessary imports from `notification.sheet.dart` for optimized performance and reduced application load time.

#### Fixed
- Added error handling in `notification.service.dart` to catch exceptions when canceling expense reminders, improving application stability.
- Resolved styling discrepancies in the transaction forms to ensure a consistent user interface across various sections.
- Fixed the sorting and filtering logic in `transaction.view.dart` to accurately display transactions based on category and type.
- Corrected color identification on credit and debit transactions for clearer distinction.

**Note:** This release focuses on enhancing the user interface with theme-based visual improvements, refining user interaction by enabling transaction edits, and optimizing background task management by removing unused components. Users are encouraged to update for a more efficient and user-friendly experience.

### Version 1.2.2

**GitHub Username:** balajimalathi  
**Date:** Thu May 15, 2025

#### Added
- Introduced a new `CategoryCollectionView` for users to select categories they care about, enhancing the user onboarding experience.
- Added a new function `updateUserBudget` in `budget.service.dart` to manage budget updates when transactions are modified.

#### Changed
- Enhanced the `transaction.form.dart` to dynamically adjust colors based on the theme (dark/light) for improved visual clarity.
- Refactored the transaction form initialization to accommodate editing existing transactions, allowing users to update transaction details seamlessly.
- Improved the notification permission request in `consent.service.dart` to initialize notifications only when permissions are granted.

#### Removed
- Removed `sync_worker.dart` and related `workmanager` dependencies from the project, streamlining the codebase and removing periodic background tasks.
- Deleted unnecessary imports from `notification.sheet.dart` for optimized performance and reduced application load time.

#### Fixed
- Added error handling in `notification.service.dart` to catch exceptions when cancelling expense reminders, improving application stability.
- Resolved styling discrepancies in the transaction forms to ensure consistent user interface across various sections.
- Fixed the sorting and filtering logic in `transaction.view.dart` to accurately display transactions based on category and type.

**Note:** This release focuses on enhancing the user interface with theme-based visual improvements, refining user interaction by enabling transaction edits, and optimizing background task management by removing unused components. Users are encouraged to update for a more efficient and user-friendly experience.

### Version 1.2.1

**GitHub Username:** balajimalathi  
**Date:** Tue May 13, 2025  

#### Added
- Introduced new image assets: `dark.png` and `light.png` in the `assets/image/` directory to support theme-based visuals.

#### Changed
- Updated `currency.service.dart` to improve the conversion logic of numbers to words by refining string formatting.
- Enhanced `about.view.dart` by adding a border radius to interactive elements for a smoother user interface.
- Simplified `notification.sheet.dart` by removing an unused import and optimizing the widget layout for better readability and maintainability.
- Adjusted the `splash.view.dart` to dynamically switch between light and dark theme images, enhancing visual consistency with theme settings.
- Refactored `transaction.form.dart` by incorporating form validators and improving the currency input formatting, enhancing user input accuracy and display.
- Removed unnecessary debug print lines from `transaction.viewmodel.dart` to clean up console output.
- Updated `pubspec.yaml` to remove unused asset paths, streamlining the asset management.

#### Fixed
- Corrected minor styling issues in transaction forms and notification sheets to ensure consistent visual presentation.

**Note:** This release focuses on enhancing the user interface with new theme-based assets, improving code readability, and refining user input handling in forms. Users are encouraged to update for a more polished experience.

### Version 1.2.0

**GitHub Username:** balajimalathi  
**Date:** Fri May 09, 2025  

#### Added
- Integrated feedback submission to the backend with a new `id` field for each feedback type in `feedback.dart`.
- Added a new `DangerZoneCard` widget for managing account and data deletion.
- Integrated backend for rating submissions with the `submitRating` function.
- Added biometric authentication using the `local_auth` package.
- Added new dependencies: `local_auth` for biometric authentication.
- Added new UI component `page.scaffold` for consistent page layout.

#### Changed
- Refactored `FeedbackView` to include form validation and submission logic.
- Updated `RateAppBottomSheet` to integrate backend rating submission.
- Made UI adjustments in `OnboardingScreen`, including padding and text style updates.
- Converted `MainActivity` from `FlutterActivity` to `FlutterFragmentActivity`.
- Modified `RootView` to utilize `BaseView` for improved structure and lifecycle management.
- Reorganized profile menu items and updated the profile view structure.

#### Fixed
- Fixed handling of empty user sessions in the `UserView`.
- Adjusted onboarding button styles for consistency across device sizes.

#### Security
- Added permission for biometric authentication in `AndroidManifest.xml`.
- Implemented biometric authentication checks within the app.

**Note:** This release includes significant backend integrations for feedback and rating systems, UI enhancements, and security updates with biometric authentication. Users are encouraged to update to benefit from improved user experience and security features.

---

### Version 1.1.0

**GitHub Username:** balajimalathi  
**Date:** Previous Release Date  

#### Removed
- Removed multiple SVG assets for banks, including `axis.svg`, `bob.svg`, `cb.svg`, `citi.svg`, `cub.svg`, `iob.svg`, `ippb.svg`, `kotak.svg`, `pnb.svg`, `sbi.svg`, `scb.svg`, `tmb.svg`, `ub.svg`, and `yes.svg`.

**Note:** This version focused on asset cleanup, removing unused SVG files for banks to streamline the assets directory.

**Version 1.2.0**

**GitHub Username:** balajimalathi  
**Date:** Fri May 09, 2025  

### Added
- Integrated feedback submission to the backend with a new `id` field for each feedback type in `feedback.dart`.
- Added a new `DangerZoneCard` widget for managing account and data deletion.
- Integrated backend for rating submissions with the `submitRating` function.
- Added biometric authentication using the `local_auth` package.
- Added new dependencies: `local_auth` for biometric authentication.
- Added new UI component `page.scaffold` for consistent page layout.
  
### Changed
- Refactored `FeedbackView` to include form validation and submission logic.
- Updated `RateAppBottomSheet` to integrate backend rating submission.
- Made UI adjustments in `OnboardingScreen`, including padding and text style updates.
- Converted `MainActivity` from `FlutterActivity` to `FlutterFragmentActivity`.
- Modified `RootView` to utilize `BaseView` for improved structure and lifecycle management.
- Reorganized profile menu items and updated the profile view structure.
  
### Fixed
- Fixed handling of empty user sessions in the `UserView`.
- Adjusted onboarding button styles for consistency across device sizes.
  
### Security
- Added permission for biometric authentication in `AndroidManifest.xml`.
- Implemented biometric authentication checks within the app.

**Note:** This release includes significant backend integrations for feedback and rating systems, UI enhancements, and security updates with biometric authentication. Users are encouraged to update to benefit from improved user experience and security features.

**Version 1.2.0**

**GitHub Username:** balajimalathi  
**Date:** Fri May 09, 2025  

### Added
- Integrated feedback submission to the backend with a new `id` field for each feedback type in `feedback.dart`.
- Added a new `DangerZoneCard` widget for managing account and data deletion.
- Integrated backend for rating submissions with `submitRating` function.
- Added biometric authentication using the `local_auth` package.
- Added new dependencies: `local_auth` for biometric authentication.
- Added new UI component `page.scaffold` for consistent page layout.
  
### Changed
- Refactored `FeedbackView` to include form validation and submission logic.
- Updated `RateAppBottomSheet` to integrate backend rating submission.
- UI adjustments in `OnboardingScreen`, including padding and text style updates.
- Converted `MainActivity` from `FlutterActivity` to `FlutterFragmentActivity`.
- Modified `RootView` to utilize `BaseView` for improved structure and lifecycle management.
- Reorganized profile menu items and updated the profile view structure.
  
### Fixed
- Fixed empty user session handling in the `UserView`.
- Adjusted onboarding button styles for consistency across device sizes.
  
### Security
- Added permission for biometric authentication in `AndroidManifest.xml`.
- Implemented biometric authentication checks within the app.

**Note:** This release includes significant backend integrations for feedback and rating systems, UI enhancements, and security updates with biometric authentication. Users are encouraged to update to benefit from improved user experience and security features.

### Version 1.5.3

**GitHub Username:** balajimalathi  
**Date:** May 07, 2025

#### Added
- **Settings Feature:**
  - Introduced a new `Settings` data class (`lib/product/data/settings.dart`) to manage URLs for terms, privacy policy, and contact information.
  - Added a `SettingsView` in `lib/view/profile/menu/settings.view.dart` to allow users to navigate to terms, privacy policy, and contact pages directly from the app. This view includes a user-friendly interface with icons and navigation capabilities.

#### Changed
- **Profile View:**
  - Enhanced the `ProfileView` (`lib/view/profile/profile.view.dart`) to include navigation to the new `SettingsView`. This allows users to easily access settings and view important app-related information.

### Version 1.5.2

**GitHub Username:** balajimalathi  
**Date:** May 03, 2025

#### Added
- **About View:**
  - Introduced a new `AboutView` in `lib/view/profile/menu/about.view.dart` to display app information, including version, release date, developer, and social media links.
  - Added `AppInfo` and `SocialLink` classes in `lib/product/data/about.dart` to manage about information and social media links.
- **Logo Component Enhancement:**
  - Added the ability to display text alongside the logo in the `Logo` component (`lib/product/components/ui/logo.dart`).

#### Changed
- **Logo Component Update:**
  - The `Logo` component has been refactored from a `StatefulWidget` to a `StatelessWidget` for a simpler structure and added an optional `text` parameter to toggle text display.
- **Profile View:**
  - Updated the Profile View (`lib/view/profile/profile.view.dart`) to include navigation to the new `AboutView` for users to access app details.

These updates introduce an intuitive `About` section to provide users with key app details and enhance the logo component for better flexibility.

### Version 1.5.1

**GitHub Username:** balajimalathi  
**Date:** May 03, 2025

#### Added
- **Content Class:**
  - Introduced a `Content` class in `lib/product/data/content.dart` to manage static content strings. This class includes an invite string for sharing purposes.

- **Share Functionality:**
  - Integrated `share_plus` package (version 11.0.0) to enable content sharing from the Profile View. Users can now share an invite link directly from their profile.

#### Changed
- **Profile View Enhancements:**
  - Modified the `onTap` behavior of a list tile in the Profile View. It now triggers the sharing functionality using `SharePlus`, providing a seamless way to share the invitation link.

- **Package Dependencies:**
  - Updated the `pubspec.yaml` and `pubspec.lock` files to include the `share_plus` package.

These updates focus on enhancing user interaction by allowing easy sharing of content, thus broadening the app's reach through user referrals.

### Version 1.5.0

**GitHub Username:** balajimalathi  
**Date:** May 03, 2025

#### Added
- **Feedback View:**
  - Introduced a new Feedback View allowing users to provide feedback on the app's performance and features. This includes a form with fields for feedback type, email, and feedback text.
  - Added a list of predefined feedback types with icons, such as 'Feature request', 'App is slow', and 'Love the design', to categorize user feedback effectively.

- **Navigation to Feedback View:**
  - Integrated navigation from the Profile View to the new Feedback View. Users can now access the feedback form directly from their profile menu, making it easier to submit feedback.

#### Changed
- **FieldBuilder Widget:**
  - Updated the FieldBuilder widget to include an optional message parameter, providing additional context or instructions for form fields.

These enhancements aim to improve user engagement by facilitating easier feedback submission and offering more structured and informative form interactions.

### Version 1.2.3

**Contributor:** balajimalathi  
**Date:** May 03, 2025

#### Fixed
- **Category Sorting:** 
  - Improved the sorting functionality for categories within the application. Categories are now sorted by name for better organization and user experience.
  
- **Transaction Sorting:** 
  - Enhanced the transaction list by implementing sorting by name. This ensures that users can easily locate transactions within their accounts, improving navigability and efficiency. 

These changes enhance the usability of the Kuber expense manager by providing more intuitive and structured sorting mechanisms for both categories and transactions.

### Version 1.4.4

**GitHub Username:** balajimalathi  
**Date:** Sat May 03, 2025

#### Added
- **FAQ Section:** Implemented a new FAQ feature to help users find common answers about using Kuber. This includes a searchable list of questions and answers related to budgeting, transaction logging, data export, bank account linking, and data security.
- **Rate Us Feature:** Introduced a "Rate Us" bottom sheet allowing users to rate their experience with the app and provide feedback. This feature includes interactive elements like Lottie animations for visual feedback and a text input for suggestions on improvements.

#### Changed
- **Profile View Navigation:** Enhanced the profile view by adding navigation to the new FAQ section. Users can now access FAQs directly from the profile menu.
- **Profile View Model Update:** Updated the profile view model to include functionality for displaying the Rate Us bottom sheet, improving user engagement with the feedback process.

This update enriches the user experience by offering improved support and feedback mechanisms, aiding users in better understanding and interacting with the Kuber app.

### Version 1.4.3

**GitHub Username:** balajimalathi  
**Date:** Sat May 03, 2025

#### Added
- **Profile Menu Enhancements:** Introduced new sections and list items in the profile view, including Account, Appearance, Notifications, Planning, and More. Each section provides intuitive navigation options for users to manage their profile settings more effectively.
- **Pill Component:** Added a new `Pill` component in the profile view to indicate the status of certain features like 'Scheduled Transactions' and 'Language'. The pill can display statuses such as In Progress, Completed, and Failed.
- **Subtitle Widget:** Added a `subTitle` widget for better section separation and readability within the profile menu.

#### Changed
- **Profile Title Update:** Changed the profile page title from "Profile" to "Kuber" for brand consistency.
- **Icon Update:** Updated icons to use emoji symbols for a more visually appealing and modern look in the profile menu.

#### Fixed
- **Null Check on WebView Controller:** Implemented a null check on `_controller` in `themed_webview.dart` to prevent potential null reference errors when evaluating JavaScript.

### Version 1.4.2

**GitHub Username:** balajimalathi  
**Date:** Sat May 03, 2025

#### Added
- **Callout Box Component:** Introduced a new `CalloutBox` widget in `lib/product/components/ui/callout.dart`. This component provides a UI element for displaying messages categorized as error, warning, success, or information, enhancing user interaction through visual cues.
- **Empty Account List Notification:** Incorporated a callout box in the `transaction.form.dart` to notify users when no accounts are available, prompting them to add an account for continued usage.

This release introduces a new user interface component that improves communication with users by providing visual notifications for various types of messages within the application.

### Version 1.4.2

**GitHub Username:** balajimalathi  
**Date:** Sat May 03, 2025

#### Added
- **Callout Box Component:** Introduced a new `CalloutBox` widget in `lib/product/components/ui/callout.dart`. This component provides a UI element for displaying messages categorized as error, warning, success, or information, enhancing user interaction through visual cues.
- **Empty Account List Notification:** Incorporated a callout box in the `transaction.form.dart` to notify users when no accounts are available, prompting them to add an account for continued usage.

This release introduces a new user interface component that improves communication with users by providing visual notifications for various types of messages within the application.

### Version 1.4.1

**GitHub Username:** balajimalathi  
**Date:** Sat May 03, 2025

#### Changed
- **Budget Calculation Logic:** Updated the budget calculation logic in `budget.service.dart` to add amounts only for transactions categorized as debit or debt.
- **Budget Detail Initialization:** Refactored the initialization of the budget, user budget, and category budgets in `budget.detail.view.dart` for improved code clarity and efficiency.
- **UI Enhancements:** Switched from using Divider in ListView to a simpler ListView.builder for category budgets in `budget.detail.view.dart`.
- **Budget Tile UI:** Replaced custom container layout with ListTile in `budget.category.tile.dart` for consistency and better UI alignment.

#### Added
- **Budget Adjustment Feature:** Introduced an adjustable budget feature in `budget.detail.view.dart` using a bottom sheet with a draggable scrollable area and form validation.
- **Form Validation:** Added form validation for budget adjustments using `flutter_form_builder` and `form_builder_validators` in `budget.detail.view.dart` to ensure user input accuracy.

#### Fixed
- **Amount Calculation Accuracy:** Addressed a calculation issue where only relevant transaction types (debit and debt) are considered for spent total in `budget.service.dart`.
- **State Management:** Resolved a state management issue by ensuring budget updates trigger the correct UI refresh in `budget.view.dart`.

This update focuses on enhancing budget management accuracy and improving the user interface for budget adjustments. The changes ensure that only relevant transactions affect the budget calculations and provide users with an intuitive way to adjust budgets directly from the app interface.

### Version 1.4.0

**GitHub Username:** balajimalathi  
**Date:** Sat May 03, 2025

#### Added
- **Account Type:** Introduced `AccountType` class with properties `id`, `icon`, and `name` for improved account management.
- **Category Type:** Added `CategoryType` enumeration to the `Category` class, supporting types such as credit, debit, savings, investment, and debt.
- **Persona-Based Categories:** Implemented persona-based category suggestions in `question.viewmodel.dart`, adding categories tailored to different user personas like Student, Salaried, Freelancer, Business Owner, Homemaker, and Retired.
- **Category Form:** Integrated a category type dropdown in `category.widget.dart` to allow users to select category types during creation.

#### Changed
- **Account Schema:** Modified `account.schema.dart` to replace the `accountType` and `type` properties with an embedded `AccountType` object and `CategoryType` enumeration.
- **Category Schema:** Updated `category.schema.dart` to include the new `CategoryType` enumeration for enhanced categorization.
- **Account Model:** Changed `id` type from `String` to `int` in `account.model.dart` for consistency with the new `AccountType` class structure.
- **Transaction Form:** Updated transaction form to use `AccountType` icon in `transaction.detail.dart` and `transaction.form.dart`.

#### Removed
- **Obsolete Properties:** Eliminated the `icon` property from the `Account` schema and related query methods that were no longer needed.
- **Deprecated Code:** Removed deprecated `accountType` string handling throughout the codebase, including query and filter methods.

#### Fixed
- **Transaction Amount Parsing:** Improved transaction amount handling by cleaning non-numeric characters in `transaction.viewmodel.dart`.
- **Account Form Handling:** Corrected the account type selection in `account.form.dart` to ensure proper mapping between the dropdown and the form data.
- **Transaction Tile:** Adjusted the amount color based on the category type in `transaction.tile.dart` to provide better visual differentiation.

This release focuses on enhancing the management of accounts and categories by introducing structured types and improving the user interface for category selection. The addition of persona-based categories aims to personalize the expense tracking experience for different user profiles.

### Version 1.2.3

**GitHub Username:** balajimalathi  
**Date:** Sat May 03, 2025

#### Added
- Introduced a new property `fuid` to the user schema to enhance user identification and management capabilities.
- Implemented various query filters for the `fuid` property, including:
  - `fuidIsNull()`
  - `fuidIsNotNull()`
  - `fuidEqualTo()`
  - `fuidGreaterThan()`
  - `fuidLessThan()`
  - `fuidBetween()`
  - `fuidStartsWith()`
  - `fuidEndsWith()`
  - `fuidContains()`
  - `fuidMatches()`
  - `fuidIsEmpty()`
  - `fuidIsNotEmpty()`
- Added sorting options for the `fuid` property:
  - `sortByFuid()`
  - `sortByFuidDesc()`
  - `thenByFuid()`
  - `thenByFuidDesc()`
- Incorporated distinct property query for `fuid` with `distinctByFuid()`.
- Included `fuidProperty()` for querying the `fuid` property specifically.

#### Fixed
- Resolved an issue where the `fuid` property was not properly integrated into the user serialization and deserialization processes. This ensures consistent data handling for the new `fuid` field.

### Version 1.4.0

**GitHub Username:** balajimalathi  
**Date:** Sat May 03, 2025

#### Added
- **Account Type:** Introduced `AccountType` class with properties `id`, `icon`, and `name` to enhance account management.
- **Category Type:** Added `CategoryType` enumeration to the `Category` class, supporting types such as credit, debit, savings, investment, and debt.
- **Persona-Based Categories:** Implemented persona-based category suggestions in `question.viewmodel.dart`, adding categories tailored to different user personas like Student, Salaried, Freelancer, Business Owner, Homemaker, and Retired.
- **Category Form:** Integrated a category type dropdown in `category.widget.dart` to allow users to select category types during creation.

#### Changed
- **Account Schema:** Modified `account.schema.dart` to replace the `accountType` and `type` properties with an embedded `AccountType` object and `CategoryType` enumeration.
- **Category Schema:** Updated `category.schema.dart` to include the new `CategoryType` enumeration for enhanced categorization.
- **Account Model:** Changed `id` type from `String` to `int` in `account.model.dart` for consistency with the new `AccountType` class structure.
- **Transaction Form:** Updated transaction form to use `AccountType` icon in `transaction.detail.dart` and `transaction.form.dart`.

#### Removed
- **Obsolete Properties:** Eliminated the `icon` property from the `Account` schema and related query methods that were no longer needed.
- **Deprecated Code:** Removed deprecated `accountType` string handling throughout the codebase, including query and filter methods.

#### Fixed
- **Transaction Amount Parsing:** Improved transaction amount handling by cleaning non-numeric characters in `transaction.viewmodel.dart`.
- **Account Form Handling:** Corrected the account type selection in `account.form.dart` to ensure proper mapping between the dropdown and the form data.
- **Transaction Tile:** Adjusted the amount color based on the category type in `transaction.tile.dart` to provide better visual differentiation.

This release focuses on enhancing the management of accounts and categories by introducing structured types and improving the user interface for category selection. The addition of persona-based categories aims to personalize the expense tracking experience for different user profiles.

### Version 1.2.3

- **GitHub Username:** balajimalathi
- **Date:** Sat May 03, 2025

#### Added
- Introduced a new property `fuid` to the user schema to enhance user identification and management capabilities.
- Implemented various query filters for the `fuid` property, including:
  - `fuidIsNull()`
  - `fuidIsNotNull()`
  - `fuidEqualTo()`
  - `fuidGreaterThan()`
  - `fuidLessThan()`
  - `fuidBetween()`
  - `fuidStartsWith()`
  - `fuidEndsWith()`
  - `fuidContains()`
  - `fuidMatches()`
  - `fuidIsEmpty()`
  - `fuidIsNotEmpty()`
- Added sorting options for the `fuid` property:
  - `sortByFuid()`
  - `sortByFuidDesc()`
  - `thenByFuid()`
  - `thenByFuidDesc()`
- Incorporated distinct property query for `fuid` with `distinctByFuid()`.
- Included `fuidProperty()` for querying the `fuid` property specifically.

#### Fixed
- Resolved an issue where the `fuid` property was not properly integrated into the user serialization and deserialization processes. This ensures consistent data handling for the new `fuid` field.

### Version 1.2.3

- **GitHub Username:** balajimalathi
- **Date:** Sat May 03, 2025

#### Added
- Introduced a new property `fuid` to the user schema to enhance user identification and management capabilities.
- Implemented various query filters for the `fuid` property, including:
  - `fuidIsNull()`
  - `fuidIsNotNull()`
  - `fuidEqualTo()`
  - `fuidGreaterThan()`
  - `fuidLessThan()`
  - `fuidBetween()`
  - `fuidStartsWith()`
  - `fuidEndsWith()`
  - `fuidContains()`
  - `fuidMatches()`
  - `fuidIsEmpty()`
  - `fuidIsNotEmpty()`
- Added sorting options for the `fuid` property:
  - `sortByFuid()`
  - `sortByFuidDesc()`
  - `thenByFuid()`
  - `thenByFuidDesc()`
- Incorporated distinct property query for `fuid` with `distinctByFuid()`.
- Included `fuidProperty()` for querying the `fuid` property specifically.

#### Fixed
- Resolved an issue where the `fuid` property was not properly integrated into the user serialization and deserialization processes. This ensures consistent data handling for the new `fuid` field.

**Version 1.4.0**

**GitHub Username:** balajimalathi  
**Date:** Sat May 03, 2025

### Added
- **Account Type:** Introduced `AccountType` class with properties `id`, `icon`, and `name` to enhance account management.
- **Category Type:** Added `CategoryType` enumeration to the `Category` class, supporting types such as credit, debit, savings, investment, and debt.
- **Persona-Based Categories:** Implemented persona-based category suggestions in `question.viewmodel.dart`, adding categories tailored to different user personas like Student, Salaried, Freelancer, Business Owner, Homemaker, and Retired.
- **Category Form:** Integrated a category type dropdown in `category.widget.dart` to allow users to select category types during creation.

### Changed
- **Account Schema:** Modified `account.schema.dart` to replace the `accountType` and `type` properties with an embedded `AccountType` object and `CategoryType` enumeration.
- **Category Schema:** Updated `category.schema.dart` to include the new `CategoryType` enumeration for enhanced categorization.
- **Account Model:** Changed `id` type from `String` to `int` in `account.model.dart` for consistency with the new `AccountType` class structure.
- **Transaction Form:** Updated transaction form to use `AccountType` icon in `transaction.detail.dart` and `transaction.form.dart`.

### Removed
- **Obsolete Properties:** Eliminated the `icon` property from the `Account` schema and related query methods that were no longer needed.
- **Deprecated Code:** Removed deprecated `accountType` string handling throughout the codebase, including query and filter methods.

### Fixed
- **Transaction Amount Parsing:** Improved transaction amount handling by cleaning non-numeric characters in `transaction.viewmodel.dart`.
- **Account Form Handling:** Corrected the account type selection in `account.form.dart` to ensure proper mapping between the dropdown and the form data.

This release focuses on enhancing the management of accounts and categories by introducing structured types and improving the user interface for category selection. The addition of persona-based categories aims to personalize the expense tracking experience for different user profiles.

**Version 1.3.1**

**GitHub Username:** balajimalathi  
**Date:** Fri May 02, 2025

### Fixed
- **Transaction Form:** Replaced `TextField` with `FormBuilderTextField` for the 'amount' input in `transaction.form.dart`, improving data handling and validation.
- **Category Initialization:** Addressed issues with category creation and assignment in `question.viewmodel.dart`, ensuring categories are initialized correctly based on user responses.
- **Category View Padding:** Adjusted padding in `category.view.dart` to enhance layout consistency and visual appeal.

### Added
- **Category Field:** Introduced a new `category` field to `DashboardConfig` in `question.model.dart` to support category-based configurations.
- **Category Print Statements:** Added print statements in `question.view.dart` for better debugging and visibility of user selections and configurations.

### Changed
- **Category Options:** Updated onboarding options in `question.viewmodel.dart` by adding new categories such as "Vegetables" and "Insurance", and rearranging existing ones for improved user experience.
- **Default Icon for Category:** Changed the default icon from '📁' to '🏠' in `category.viewmodel.dart` to standardize the visual representation of unnamed categories.
- **Icon Order:** Modified the order of icons in `category.widget.dart` to better reflect the essentials and health categories.

### Removed
- **Obsolete Code:** Cleaned up obsolete code in `category.view.dart` and `category.viewmodel.dart` for a leaner and more maintainable codebase.
- **Commented Code:** Removed commented-out code in `transaction.form.dart` for a cleaner implementation.

### Security
- N/A

This update enhances category management and transaction form handling, ensuring a more intuitive experience for users tracking their expenses.

**Version 1.3.0**

**GitHub Username:** balajimalathi  
**Date:** Fri May 02, 2025

### Added
- Introduced a new optional `fuid` field to the `User` schema to enhance user identification and management.
- Added new routes for the onboarding and questionnaire screens in `route_constant.dart`.
- Integrated `OnboardingScreen` and `QuestionView` into the router configuration to facilitate navigation.
- Implemented a `submit` method in `QuestionViewModel` to handle saving user data and navigating to the home screen.
- Added `confetti.html` file for enhanced visual effects.
- Incorporated Lottie animations and confetti effects in the `YayView` for a more engaging user experience.

### Changed
- Updated `ThemedWebView` to include a URL parameter for dynamic content loading.
- Modified button styling in `ShadcnStyle` to ensure consistent sizing across components.
- Updated navigation logic in `onboarding.view.dart` to use `RouterService` for transitioning to the questionnaire screen.
- Refined the `configureDashboard` method in `QuestionViewModel` for improved readability and maintainability.
- Adjusted navigation in `SplashViewModel` to route to the onboarding screen instead of the home screen.
- Enhanced user feedback in `TransactionView` with `toastification` for missing categories.

### Fixed
- Corrected the `onLoadStop` method in `ThemedWebView` to ensure proper theme application.
- Streamlined the `configureDashboard` method in `QuestionViewModel` to improve readability and maintainability.

### Deprecated
- Deprecated the `_getPersona` method in `QuestionViewModel` as persona handling is now managed directly.

### Removed
- Removed obsolete code and comments in `transaction.form.dart` for cleaner implementation.
- Eliminated the `_getPersona` helper function in `QuestionViewModel`.

### Security
- N/A

This release focuses on enhancing the onboarding experience for new users by connecting the splash screen to a new onboarding process with integrated questions, improving user data handling, and refining navigation logic throughout the application.

**Version 1.3.0**

**GitHub Username:** balajimalathi  
**Date:** Fri May 02, 2025

### Added
- Introduced a new optional `fuid` field to the `User` schema to enhance user identification and management.
- Added new routes for the onboarding and questionnaire screens in `route_constant.dart`.
- Integrated `OnboardingScreen` and `QuestionView` into the router configuration to facilitate navigation.
- Implemented a `submit` method in `QuestionViewModel` to handle saving user data and navigating to the home screen.

### Changed
- Updated navigation logic in `onboarding.view.dart` to use `RouterService` for transitioning to the questionnaire screen.
- Modified `init` method in `QuestionViewModel` to initialize `uid` from preferences.
- Refined the logic in `toggleOption` within `QuestionViewModel` for better handling of multi-select questions.
- Adjusted navigation in `SplashViewModel` to route to the onboarding screen instead of the home screen.

### Fixed
- Removed redundant `context` parameter from toastification calls in `account.viewmodel.dart` and `category.viewmodel.dart` to prevent potential null context issues.
- Streamlined the `configureDashboard` method in `QuestionViewModel` to improve readability and maintainability.

### Deprecated
- N/A

### Removed
- N/A

### Security
- N/A

This release focuses on enhancing the onboarding experience for new users by connecting the splash screen to a new onboarding process with integrated questions, improving user data handling, and refining navigation logic throughout the application.

### Version 15.1.1
- **GitHub Username:** balajimalathi
- **Date:** Tue Apr 29, 2025

#### Fixed
- **Budget Calculations:** Corrected the logic for budget calculations within the `BudgetService` and `BudgetViewModel` to ensure accurate tracking of spent amounts. This fix addresses issues with updating user budgets and category budgets, particularly when transactions are associated with specific categories.

#### Changed
- **Budget View Refresh:** Modified the budget view functionality to automatically refresh the budget data upon successful completion of budget-related actions, providing users with up-to-date information immediately.
- **Category Form Autofocus:** Enabled autofocus for the category name input field in the `CategoryFormWidget`, enhancing the user experience by allowing immediate text entry.

---

### Version 15.1.0
- **GitHub Username:** balajimalathi
- **Date:** Tue Apr 29, 2025

#### Added
- **Chart Integrations:** Introduced interactive chart support by adding several HTML files for different chart types, enhancing the application's data visualization capabilities.
- **Themed WebView Component:** Implemented a new `ThemedWebView` component to dynamically render web content with theme support.
- **Flutter InAppWebView Package:** Added the `flutter_inappwebview` package (version 6.1.5) for enhanced web view capabilities within the app.

#### Changed
- **Background Colors in Material Theme:** Updated background colors in `MaterialTheme` to improve visual consistency across different themes.
- **Home View Enhancements:** Integrated `ThemedWebView` into the home view to display interactive charts, enriching the visual appeal and functionality.
- **Profile ViewModel Optimization:** Streamlined theme management processes for easier and more efficient updates using Provider.

#### Dependencies
- **Updated pubspec.yaml and pubspec.lock:** Integrated `flutter_inappwebview` and related dependencies, ensuring cross-platform web view support.

This update focuses on enhancing the user experience by integrating interactive charts and improving the visual theming of the application, offering users a more engaging and dynamic interface for managing their expenses.

### Version 15.1.0
- **GitHub Username:** balajimalathi
- **Date:** Tue Apr 29, 2025

#### Added
- **Chart Integrations:** Introduced interactive chart support by adding the following HTML files:
  - `area-interactive.html`
  - `bar-interactive.html`
  - `bar-multiple.html`
  - `line-interactive.html`
  - `pie-donut.html`
  - `pie-legend.html`
  - `radical-stacked.html`
- **Themed WebView Component:** Implemented a new `ThemedWebView` component to dynamically render web content with theme support.
- **Flutter InAppWebView Package:** Added the `flutter_inappwebview` package (version 6.1.5) for enhanced web view capabilities within the app.

#### Changed
- **Background Colors in Material Theme:** Updated background colors in `MaterialTheme` to improve visual consistency:
  - Light theme background changed from `#fff8f2` to `#fffebe1`.
  - Dark theme background changed from `#181309` to `#1e1709`.
- **Home View Enhancements:** Integrated `ThemedWebView` into the home view, providing a new visual element for displaying interactive charts.
- **Profile ViewModel Optimization:** Enhanced theme management by simplifying the method for changing theme values using Provider.

#### Dependencies
- **Updated pubspec.yaml and pubspec.lock:** Integrated `flutter_inappwebview` and related transitive dependencies for cross-platform web view support, ensuring compatibility with various operating systems like Android, iOS, macOS, and Windows.

This update focuses on enhancing the user experience by integrating interactive charts and improving the visual theming of the application, thereby offering users a more engaging and dynamic interface for managing their expenses.

### Version 15.0.0
- **GitHub Username:** balajimalathi
- **Date:** Mon Apr 28, 2025

#### Added
- **Indian Currency Formatting for Integers:** Added a new extension `IndianCurrencyFormat3` for formatting integers into Indian currency style.
- **Scroll Handle Widget:** Introduced a `ScrollHandle` widget to enhance UI aesthetics in scrollable components.
- **Budget Detail View:** Added a comprehensive `BudgetDetail` view to display detailed budget information, including categories and analytics.
- **Period Management in Budgets:** Implemented a `PeriodItem` model to manage different budgeting periods such as daily, weekly, monthly, and yearly.
- **Category Budget Tile:** Developed `BudgetCategoryTile` for displaying category-specific budget details in a structured format.
- **Card Scaffold Component:** Introduced a `CardScaffold` component for consistent card-style presentation of budget insights.
- **Enhanced Bottom Sheet for Categories:** Added a bottom sheet to manage category budgets with improved interaction and visual feedback.
  
#### Changed
- **Routing Updates:** Added a new route for `budgetDetail` to facilitate navigation to the budget detail view.
- **Budget Service Enhancements:** Improved the logic in `BudgetService` for retrieving user budgets, now supporting dynamic date filters.
- **ViewModel Enhancements:** Updated `BudgetViewModel` to manage selected date and integrate with the new period model for better budget handling.

#### Fixed
- **General Refactoring:** Improved code readability and maintainability by refactoring existing code and removing commented-out sections.
- **Budget Retrieval Logic:** Corrected the logic for fetching budgets in `BudgetViewModel` to support date-based retrieval, enhancing accuracy.

This release significantly enhances the budget management capabilities by introducing detailed views, period management, and improved interaction with budget categories, delivering a more intuitive user experience.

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