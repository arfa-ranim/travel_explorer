# Travel Explorer

A Flutter app to explore the countries of the world, see the live weather, convert a travel budget and plan trips.

## Screenshots

| Explore | Detail | Trip budget | My Trips |
|---|---|---|---|
| ![Explore](screenshots/explore.png) | ![Detail](screenshots/detail.png) | ![Budget](screenshots/budget.png) | ![My Trips](screenshots/trips.png) |

## Features

- Grid of all countries (flag, name, capital), loaded with pagination (3 pages of 100)
- Search as you type, filter by region, sort by name or population
- Pull to refresh, loading spinner, clear error messages with Retry
- Detail screen with capital, region, population, area, currency and **live weather**
- Favorites (♥) that update on every screen and are saved on the device
- Plan a trip (dates + notes), see favorites and trips in **My Trips**
- **Personal twist: Trip budget** (see below)

## APIs used

| API | What for |
|---|---|
| [REST Countries v5](https://restcountries.com) | Country data (name, flag, capital, region, population, currency, coordinates, area). Needs an API key. |
| [Open-Meteo](https://open-meteo.com) | Current weather, using each country's latitude and longitude |
| [Frankfurter](https://frankfurter.dev) | Exchange rates from EUR to the country's currency (personal twist) |

## How to run

1. Create a free account on restcountries.com and get an API key.
2. Copy `env.example.json` to `env.json` and put your key inside.
   `env.json` is in `.gitignore`, so the key is never pushed to GitHub.
3. Install the packages and run:

```
flutter pub get
flutter run --dart-define-from-file=env.json
```

**Running on Chrome:** add `localhost` to your key's allowed origins on restcountries.com, and use a fixed port so favorites and trips are kept between runs:

```
flutter run -d chrome --dart-define-from-file=env.json --web-port=8080
```

## Personal twist: Trip budget

On the Detail screen, the user types a daily budget in EUR and the app converts it into the destination's currency with the Frankfurter API (for example 50 EUR = 8721 JPY per day for Japan).

- The app first checks the list of currencies Frankfurter supports. If the currency is not supported (for example TND or AFN), it shows a clear message instead of sending a request that would fail.
- The exchange rate is loaded once when the page opens. Changing the amount only recalculates, it does not send new requests.

(I emailed my teacher on 10/12/2026 to confirm this twist choice.)

## Project structure

```
lib/
  main.dart                 MultiProvider at the top of the app
  models/                   Country, Weather, Trip (fromJson / toJson)
  services/                 All HTTP code: CountryService, WeatherService, CurrencyService, ApiException
  providers/                App state: CountriesProvider (list + search/filter/sort), FavoritesProvider, TripsProvider
  screens/                  Home (bottom bar), Explore, Detail, Add trip, My Trips
  widgets/                  CountryCard, ErrorView, WeatherCard, BudgetCard
```

## AI usage

See [AI_LOG.md](AI_LOG.md).