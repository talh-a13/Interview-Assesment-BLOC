# Price Watch

A Flutter app that monitors crypto asset prices, demonstrating Clean Architecture with BLoC, caching strategies, and robust testing.

## Features

- **Price Monitoring**: Real-time prices for Bitcoin, Ethereum, Ripple, Litecoin, and Cardano.
- **Cache-First Strategy**: Optionally display cached data immediately to improve UX.
- **Pull-to-Refresh**: Manually update data.
- **Stale Data Indicator**: Visual cue when showing cached (stale) data.
- **Error Handling**: Graceful error states with retry options.

## Architecture

The project follows a clean architecture with three layers:

1.  **Domain**: Entities (`AssetPrice`) and Repository Interfaces (`PriceRepository`). Pure Dart, no Flutter dependencies.
2.  **Data**: Repository Implementation (`PriceRepositoryImpl`) and API Clients (`CoinGeckoApiClient`). Handles data fetching and caching.
3.  **Presentation**: BLoC (`PriceBloc`, `PriceEvent`, `PriceState`) and UI (`PriceScreen`). Manages state and UI rendering.

## Setup & Run

1.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```

2.  **Run Code Generation** (for tests):
    ```bash
    flutter pub run build_runner build
    ```

3.  **Run App**:
    ```bash
    flutter run
    ```

4.  **Run Tests**:
    ```bash
    flutter test
    ```

## Decisions & Trade-offs

-   **CoinGecko API**: Used public API; simple implementation assumes happy path for network mostly, but handles non-200.
-   **In-Memory Cache**: `PriceRepositoryImpl` uses a simple List for caching. For production, local storage (Hive/SharedPreferences) would be better for persistence across restarts.
-   **BLoC**: Used standard `bloc` library for predictable state management.
-   **Cache-First Logic**: Implemented in BLoC. When enabled, it emits cached data (if available) with `isStale: true` immediately, then fetches fresh data.
