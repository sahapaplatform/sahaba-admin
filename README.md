# Menue admin (Flutter Web)

Admin panel for the Menue platform. One Flutter web app, served as static files from `dist/` on Vercel.
Everything is read from and written to the Supabase `api` Edge Function. No static data in the UI.

## Code layout

```
lib/
  main.dart                  Bootstrap only: restore session, run the app.
  app/
    app.dart                 Root widget: login / password reset / shell switch.
    theme.dart               The single app theme.
    routes.dart              Screen list: URL path, title, icon, page builder (order = side menu).
  core/                      Shared by all features. Import everything with core/core.dart.
    config/config.dart       Backend URL and public key.
    network/api.dart         API client: auth, token refresh, GET cache, CRUD helpers.
    constants/
      app_strings.dart       Shared Arabic labels (order status, payment method/status).
      api_errors.dart        Arabic messages for backend error codes.
    theme/app_colors.dart    Brand and status colors.
    utils/                   format.dart (money, dates, numbers), compress.dart (image compression).
    widgets/                 Shared widgets: feedback.dart (toast, confirm, checked dialogs),
                             common_widgets.dart (headers, loader, chips, pickers), forms.dart (image field, form dialog).
  features/<feature>/        One folder per screen group.
    presentation/            Pages and the widgets only that feature uses.
    domain/                  Feature models/data bundles (restaurants has one so far).
    data/                    Feature API calls (add here when a feature outgrows core/network/api.dart).
```

Features: overview, orders, restaurants, menu, modifiers, coupons, zones, locations, plans, payments, audit, auth, shell.

## Rules for growth

- A new screen: create `features/<name>/presentation/<name>_page.dart` and add one `AppRoute` in `app/routes.dart`.
  The URL path, side menu entry and refresh/back behavior come from that line.
- A widget used by two or more features goes to `core/widgets/`. Otherwise keep it inside its feature.
- Shared text goes to `core/constants/`, shared colors to `core/theme/`, never inline in two places.
- Navigation uses real URLs (`/restaurants`, `/menu`, ...). Refresh keeps the page; back/forward work.
  The screen is also kept in `sessionStorage` (`menue.screen`), and `web/splash.js` records
  whether the page was reloaded, so a reload always reopens the screen the user was on even
  when the browser reloads an older address.
- Every screen is wrapped in `PullToRefresh` (see `core/widgets/common_widgets.dart`): pulling
  down with a finger, or dragging down with a mouse, clears the GET cache and reloads that
  screen's data. Keep the page's `_reload()` and its scrollable as the direct body of the page.
- Pages reload data when you navigate to them, never on keyboard or resize.
- Dialogs that validate must use `showDialogChecked` or `showForm(check: ...)` so a wrong save keeps the user's input.

## Build and deploy

```
flutter build web is wrapped by tool/build_web.sh   # builds into dist/
git push origin main                                # Vercel publishes dist/
```
Always run `tool/build_web.sh` and commit `dist/` together with the code.

## Known follow-ups

- Screens still pass API rows as `Map<String, dynamic>`. Typed models per feature (`domain/`) are the next step.
- Screen-specific Arabic text is still inline in each page; move it to per-feature string files when touching a screen.
