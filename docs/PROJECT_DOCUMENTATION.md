# Zad — Project Technical Documentation

## 1. Project Summary

Zad (زاد) is an Arabic right-to-left grocery shopping application implemented with Flutter for the Mobile Computing course. The project follows the supplied Figma design and combines a product-browsing experience with product details, a shared shopping cart, favorites, and local account/profile flows.

**Design reference:** [Zad — E-commerce App (Figma)](https://www.figma.com/design/KnD14xftPEUP59BYiosr31/E-commerce-app---Flutter-project--Copy-?node-id=0-1)

**Product API:** [DummyJSON](https://dummyjson.com/docs/products)

## 2. Functional Scope

| Area | Implemented functionality |
|---|---|
| Splash and onboarding | Animated splash transition, three onboarding pages, swipe navigation, indicators, Skip and Start actions. |
| Login | Email/password form validation, password visibility, Remember Me UI, guest access, and navigation to registration. |
| Sign Up | First name, last name, email, and password fields with validation and navigation to the main application. |
| Home | Greeting/address area, search, offers, advertisement carousel, brands row, and API-backed recommended products. |
| Categories | Searchable category grid and navigation to category-specific products. |
| Category Products | Category-based product loading, search, filters/tabs, sorting, and a two-column product grid. |
| Product Details | Product information, image gallery selection, Hero transition, AnimatedSwitcher, favorites, quantity selection, similar products, and add-to-cart feedback. |
| Cart | Shared cart items, quantity updates, totals, removal confirmation, delivery-slot demonstration, suggestions, empty state, and demo checkout. |
| Profile | Local user details, profile editing, favorites access, and logout confirmation. |

## 3. Application Navigation

The application uses named routes declared in `lib/constants/app_routes.dart`. Product and category objects are passed through route arguments where required. The main shell hosts the primary navigation areas and preserves tab state. The cart is accessible through the cart shortcut in the application UI.

The high-level flow is:

```mermaid
flowchart TD
    Splash --> Onboarding --> Login
    Login --> SignUp
    Login --> Main
    SignUp --> Main
    Guest[Guest access] --> Main
    Main --> Home
    Main --> Categories
    Main --> Profile
    Main --> Cart
    Home --> Details[Product Details]
    Categories --> CategoryProducts[Category Products]
    CategoryProducts --> Details
    Details --> Cart
```

## 4. Technical Design

### 4.1 Application configuration

`lib/main.dart` defines `ZadApp` and configures the application title, theme, Arabic locale, localization delegates, scroll behavior, responsive phone-width frame, initial route, and named-route table.

### 4.2 Code organization

- `lib/screens/`: screen-level UI and interaction logic.
- `lib/widgets/`: reusable interface components and home/category sections.
- `lib/models/`: product, category, cart, onboarding, and offer data models.
- `lib/services/`: API access and shared local application state.
- `lib/constants/`: routes, colors, theme, strings, and category configuration.
- `assets/`: bundled fonts, product imagery, icons, category imagery, and other visual resources.
- `test/`: widget tests for account flows and layout behavior.

### 4.3 Reusable components

The application uses shared components such as `ProductCard`, `ProductImage`, `QuantityStepper`, `PriceText`, `SearchField`, `LoadingView`, `ErrorView`, `PageIndicator`, and `CircleArrowButton`. Reuse keeps common interactions and presentation consistent across screens.

## 5. API Integration and Models

API access is centralized in `lib/services/api_service.dart` and uses `https://dummyjson.com`.

| Use case | Request |
|---|---|
| Home products | `GET /products?limit=30` |
| Products by category | `GET /products/category/{slug}` |
| Product search | `GET /products/search?q={query}` |
| Product details data | `GET /products/{id}` |
| Available API categories | `GET /products/categories` |

`Product` in `lib/models/product.dart` maps product JSON into typed application data. `Category` in `lib/models/category.dart` represents category information and product-source configuration. The displayed category catalog is configured in `lib/constants/app_categories.dart`; locally configured products supplement API categories where required by the grocery-app design.

API-backed content uses loading, success, error/retry, and applicable empty-result states. DummyJSON is a sample data source, not a live grocery inventory service.

## 6. Local State and Interactions

### 6.1 Cart and favorites

`CartService` in `lib/services/cart_service.dart` is the shared local source for cart and favorites interactions. It supports adding products, changing quantities, removing items, clearing the cart, calculating totals/counts, and toggling favorites. A `ValueNotifier` notifies listening widgets when shared data changes.

### 6.2 User session

`UserSession` in `lib/services/user_session.dart` maintains the current demo user through a `ValueNotifier`. The local session supports guest access, demo registration/login flow, profile updates, and logout. Data is held in memory and is not persisted after the app closes.

### 6.3 Form and dialog interactions

Login and registration use form validation. Destructive cart and logout actions use confirmation dialogs. User feedback is presented through SnackBars or informational UI messages where appropriate.

## 7. Design and Responsiveness

The UI follows the Arabic Figma reference and uses RTL layout. Shared colors are defined in `AppColors`; typography and component styling are configured in `AppTheme`. El Messiri is bundled for Arabic text, while Plus Jakarta Sans is used for numeric price styling.

`PhoneFrame` constrains the app to a maximum width of 430 logical pixels on wider windows. `AppScrollBehavior` enables mouse dragging for scrollable content in web and desktop builds. Layouts should be checked at compact widths to catch overflow and scrolling issues.

## 8. Course Concepts Demonstrated

The implementation demonstrates Flutter screens and layout widgets, stateful interactions, validated forms, named routes and route arguments, scrollable lists and grids, HTTP requests, JSON model parsing, FutureBuilder loading/error/retry handling, dialogs and SnackBars, implicit animations, an explicit `AnimationController` animation, and a Hero transition.

## 9. Verification and Build Commands

Run from the repository root:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter run -d chrome
```

For an Android release build:

```bash
flutter build apk --release
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

**Latest reported local verification:** Flutter analysis reported no issues, all 15 tests passed, Chrome launch succeeded, and the release APK build completed successfully. These results describe the local verification reported for this project and should be re-run after later code changes.

## 10. Team Responsibilities

### Haneen Al-Metwally

- Splash screen and onboarding flow.
- Home screen and product-browsing sections.
- Categories and Category Products screens.

### Tasneem Shaaban

- Login and Sign Up screens.
- Product Details screen.
- Cart screen and shopping interactions.
- Profile screen and local user-session interactions.

### Shared work

The project foundation includes application setup, navigation integration, design system, models, API integration, shared services, and reusable widgets. Changes to shared files were coordinated to keep the feature areas compatible.

## 11. Known Scope Limitations

The current application is a course demonstration, not a production commerce platform:

- Login and registration are not connected to a remote authentication service.
- Google and Apple provider sign-in are not integrated.
- User session, cart, and favorites are local in-memory state and are not persisted after closing the app.
- Password recovery is informational/demo-only.
- Checkout does not process payment or submit a real order.
- Delivery scheduling, address management, order history, AI features, subscriptions, and settings are not connected to backend services.
- Product data comes from DummyJSON sample data and does not represent live stock or pricing.

Production deployment would require backend authentication, persistent storage, inventory/order services, and payment integration.
