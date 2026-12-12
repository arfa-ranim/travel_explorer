# AI log

## Entry 1: Planning and code draft
**What I asked:** I gave Claude the project brief and my course slides (Sessions 4–6) and asked it to explain each step and draft the code following the architecture we use in class (models / services / providers / screens).
**What the AI produced:** An explanation of each step and a draft of each file.
**What I did myself:**
- Set up the whole environment: Flutter, Android SDK command-line tools and licenses, Developer Mode, API key, env.json + .gitignore, GitHub repo.
- Added the code one step at a time: for each file I read the code and its explanation and made sure I understood it before adding it to my project. When something was unclear, I asked for more explanation (for example what `offset` does in the pagination loop).
- Tested each step on Chrome before committing, and worked with one branch per feature (commit, merge, push).
- Tested the API in the browser first and compared the real JSON with the model.
  **What was wrong and what I changed:**
- The test URL used `&apikey=` and gave the error `general.auth_key_missing`. I checked the REST Countries docs: the correct parameter is `&api-key=` (with a dash).
- My first commit had empty model files (not saved), which caused "Type 'Country' not found". I filled them and made a separate fix commit.

## Entry 2: Problems running on Chrome
**What I asked:** Why some flags didn't show, why favorites disappeared, and why Japan showed the wrong flag.
**What the AI produced:** Explanations and small fixes.
**What was wrong and what I changed:**
- Some flags were blocked by Chrome (CORS). Fix: `webHtmlElementStrategy: WebHtmlElementStrategy.fallback` on `Image.network`.
- Favorites were lost between runs because Flutter web picks a new port each time, and browser storage belongs to one address. Fix: `--web-port=8080` in the run arguments.
- Data was lost when I closed the Chrome window with X. I learned to stop the app with the Stop button in Android Studio, or to test with a browser reload.
- After a search, the Japan card showed the Azerbaijan flag because the grid reused old cards. Fix: `key: ValueKey(list[i].name)` on each `CountryCard`.


## Entry 3: Weather icon and personal twist
**What I asked:** Why the weather icon was always a sun (even with "Rain"), and how to add the Trip budget twist.
**What the AI produced:** A small `_iconFor(code)` method in `WeatherCard`, and the code for `CurrencyService` and `BudgetCard`.
**What was wrong and what I changed:**
- The first weather card always showed a sun icon. Now the icon is chosen from the weather code, in the widget (UI layer), not in the model.
- One run failed with "Unable to find suitable Visual Studio toolchain" because Android Studio had switched the device to Windows. I switched it back to Chrome.
- I tested the twist on several countries: Japan converts correctly (50 EUR = 8721 JPY), and unsupported currencies (AFN, BIF, TND) show a clear message.