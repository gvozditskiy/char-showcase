# Char

Char is a Flutter app with four user journeys: a character feed, a character builder, a rate-the-app survey and a
settings tab. It runs offline: characters come from a bundled JSON file, and image generation is faked.

Every journey is its own package, shared data lives in domain packages, and the app itself only wires them together.
The rules that keep it that way are checked in CI.

## Why this architecture

The goal is that a feature can be changed, tested and reasoned about without opening the rest of the app.

- **Features cannot reach each other.** A feature's `pubspec.yaml` does not list other features, so a call from
  `cards` into `cyoc` does not compile. Cross-feature behaviour goes through an exit the shell implements, so
  changing what "a character was liked" leads to is a one-line change in `lib/shell/exits/`.
- **Implementations are replaceable.** Features see `CharacterRepository`, not the fake that reads JSON. Swapping in
  a network implementation touches `characters_impl` and nothing else, and the contract suite in
  `characters_api_testing` tells you whether the new implementation behaves like the old one.
- **One source of truth for data.** Screens do not pass results to each other. A like on the details page reaches
  the feed through `watchCharacters()`, so two screens cannot show different versions of the same character.
- **Object lifetimes follow the screens.** A page's scope is created with the page and disposed with it, closing its
  cubits and subscriptions. Two details pages for different characters have two scopes and do not share state.
- **Every screen opens from a URL.** Routes carry ids, never objects, so a screen behaves the same whether it is
  opened from a tap, a push notification or a deep link.
- **Tests stay small.** A cubit is tested with fakes of the domain interfaces; DI wiring has its own registration
  tests; a repository is tested once against the contract suite.
- **The structure does not erode.** Layer rules, DI access, top-level code and UI literals are checked in CI, so a
  shortcut fails the build instead of waiting for a reviewer to notice it.

## What it costs

- **More files per change.** A new cross-feature action touches three places: the exit in the feature, its
  implementation in the shell, and the target. A new feature needs a package with its `pubspec.yaml`, barrel,
  component and module.
- **Indirection.** Following a tap to its destination goes feature → exit → shell → another feature. The diagrams
  below are the map; without them the flow is harder to trace than a direct call.
- **More code in the data layer.** Watch streams that replay the current value and suppress duplicates, `Result`
  types instead of exceptions, and contract suites are more code than a repository with plain methods.
- **Hand-written wiring.** DI modules are written by hand, without code generation, so every new constructor
  parameter is also a line in a module.
- **Tests run per package.** The repo is a pub workspace (Dart 3.6+), so there is one `pub get`, one
  `pubspec.lock` and one analyzer context for all packages, and `flutter analyze` at the root covers everything.
  `flutter test` does not: it runs one package at a time, so CI loops over the packages. The four check scripts in
  `tool/` are also ours to maintain.
- **Not worth it for a small app.** With a handful of screens and one developer a single package is simpler. The
  payoff starts when several people work on different features at the same time.

## Run

```sh
flutter pub get
flutter run
```

## Test

```sh
flutter analyze
flutter test                                   # app shell tests
for d in $(find packages -name pubspec.yaml -not -path '*/build/*' -exec dirname {} \;); do
  [ -d "$d/test" ] && (cd "$d" && flutter test)
done                                           # every package
```

## Packages

| Package | Layer | What is inside |
|---|---|---|
| `lib/` | app shell | `main`, the root DI component, the router, exits implementations, the nav bar |
| `packages/core` | infra | DI scopes on get_it, `AppScope`/`FeatureScope`/`RouteScope`, `Result`, `SafeCubit`, analytics pipeline, logger, preferences |
| `packages/navigation` | infra | `AppNavigator`, `PathInfo`, `CharRoute`/`CharShellRoute`, page transitions, `RouteStack` |
| `packages/common_ui` | ui kit | palette (light and dark), text styles, spacing and radius tokens, shared widgets |
| `packages/domains/characters/characters_api` | domain API | `CharacterModel`, `CharacterRepository`, `CharacterError` |
| `packages/domains/characters/characters_impl` | domain impl | fake repository over the bundled JSON; exports only `CharactersComponent` |
| `packages/domains/characters/characters_api_testing` | contract tests | the suite every `CharacterRepository` must pass |
| `packages/domains/settings/settings_api` | domain API | `AppThemeMode`, `ThemeSettingsRepository`, `SettingsError` |
| `packages/domains/settings/settings_impl` | domain impl | theme mode in shared preferences; exports only `SettingsComponent` |
| `packages/domains/settings/settings_api_testing` | contract tests | the suite every `ThemeSettingsRepository` must pass |
| `packages/kits/survey` | kit | survey engine: screens from a JSON config, handlers per screen, opened by id |
| `packages/features/cards` | feature | paginated feed, likes, character details |
| `packages/features/cyoc` | feature | step-by-step character builder with a fake generation service |
| `packages/features/profile` | feature | settings: theme switch, "Rate app" |
| `packages/features/rate_app` | feature | the rate-app survey content and when to offer it |

## Package graph

Generated from the `pubspec.yaml` files (`python3 tool/check_deps.py . --config tool/arch_layers.json --report`).
Arrows point from a package to what it depends on. `core` is left out to keep the picture readable: every package
except `common_ui` and `navigation` depends on it.

```mermaid
flowchart TB
  subgraph shell["app shell"]
    char["char (lib/)"]
  end
  subgraph features["features"]
    cards
    cyoc
    profile
    rate_app
  end
  subgraph kits["kits"]
    survey
  end
  subgraph domains["domains"]
    characters_api
    characters_impl
    settings_api
    settings_impl
  end
  subgraph base["ui kit and infra"]
    common_ui
    navigation
  end

  char --> cards & cyoc & profile & rate_app & survey
  char --> characters_impl & settings_impl & settings_api
  char --> common_ui & navigation

  cards --> characters_api & common_ui & navigation
  cyoc --> characters_api & common_ui & navigation
  profile --> settings_api & common_ui & navigation
  rate_app --> survey
  survey --> common_ui & navigation

  characters_impl --> characters_api
  settings_impl --> settings_api
```

What the graph shows, and what `tool/check_deps.py` enforces on every push:

- Features never depend on each other. `cards` does not know that `cyoc` exists.
- Only the app shell depends on `*_impl`. Features see interfaces from `*_api`.
- A kit (`survey`) knows no feature; `rate_app` plugs into it, not the other way round.
- `common_ui` depends on no internal package, so a button cannot pull in the data layer.
- A declared internal dependency that is never imported fails the check (`--fail-unused`).

## How the pieces talk

A feature never calls another feature. It reports what happened in its own words (an exit), and the shell decides
what that means. Data that two features share lives in a domain, and both watch it.

```mermaid
flowchart LR
  subgraph cards_f["cards"]
    feed["CardsFeedCubit"]
    details["CardDetailsCubit"]
  end
  subgraph cyoc_f["cyoc"]
    builder["CyocCreationCubit"]
  end
  subgraph profile_f["profile"]
    settings["AppSettingsCubit"]
  end
  subgraph shell_f["app shell: lib/shell/exits"]
    ce["CardsExitsImpl"]
    ye["CyocExitsImpl"]
    pe["ProfileExitsImpl"]
  end
  subgraph rate_f["rate_app"]
    prompter["RateAppInputs"]
  end
  repo[("CharacterRepository")]
  launcher["SurveyLauncher (survey kit)"]

  feed -- "characterLiked / createCharacterRequested" --> ce
  details -- "characterLiked" --> ce
  builder -- "characterCreated" --> ye
  settings -- "rateAppRequested" --> pe
  ce -- "offerAfterFirstLike" --> prompter
  ce -- "open builder" --> builder
  ye -- "go to /cards" --> feed
  pe -- "showRatePrompt" --> prompter
  prompter -- "open('rate_app')" --> launcher
  feed & details & builder <-- "watch / like / create" --> repo
```

- Exits are named after events (`characterLiked`, `characterCreated`), not screens. The shell turns each one into
  one decision: a navigation or a call into another package's inputs.
- A screen returns no data. When the builder creates a character, the feed learns about it from
  `CharacterRepository.watchCharacters()`, not from a navigation result.
- Commands return `Result<T, E>` with a domain error (`CharacterError.notFound`, `SettingsError.storageFailed`).
  The cubit that started the command shows the error; every screen gets the new state from the watch stream.

## Dependency injection

DI is a tree of scopes. Each scope is a `GetIt.asNewInstance()` with a link to its parent, so lookup goes up the
tree only, and two open pages cannot see each other's objects. Nothing touches `GetIt.instance`. Registration is
written by hand, without code generation.

```mermaid
flowchart TB
  app["app scope: DependencyScope.root(MainComponent.register)<br/>AppModule, CharactersComponent, SettingsComponent,<br/>RateAppComponent, SurveyCatalogModule, SurveyKitComponent, ExitsModule"]
  navbar["nav_bar: NavBarController"]
  cardsS["cards (feature): LikeCharacterUseCase, CardsFeedCubit"]
  detailsS["card:&lt;id&gt; (entity page): CardDetailsCubit"]
  cyocS["cyoc (feature): CyocCreationCubit + generation, assets, suggestions"]
  profileS["profile (feature): AppSettingsCubit"]
  surveyS["survey:&lt;id&gt; (entity page): survey bloc, answers, handlers"]
  screenS["survey.screen:&lt;key&gt;: SurveyCoverCubit or RatingSurveyCubit"]

  app --> navbar
  app --> cardsS
  cardsS --> detailsS
  app --> cyocS
  app --> profileS
  app --> surveyS
  surveyS --> screenS
```

A feature has one DI component, and its root route creates it. The component creates one or more modules; both
live in the package's `di/` folder:

```dart
class CardsModule {
  CardsModule(this._r) {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r
      ..singleton<LikeCharacterUseCase>(
        (r) => LikeCharacterUseCase(
          r.get<CharacterRepository>(),
          r.get<CardsExits>(),
          r.get<AnalyticsService>(),
        ),
      )
      ..singleton<CardsFeedCubit>(
        (r) => CardsFeedCubit(
          r.get<CharacterRepository>(),
          r.get<CardsExits>(),
          r.get<AppNavigator>(),
          r.get<AnalyticsService>(),
          r.get<Logger>(),
          r.get<LikeCharacterUseCase>(),
        ),
        dispose: (c) => unawaited(c.close()),
      );
  }
}

abstract final class CardsComponent {
  static const scope = 'cards';

  static void register(Registrar r) => CardsModule(r);
}
```

The feature's root route opens the scope with `FeatureScope`. A page under it names the one object it needs as the
type parameter of `RouteScope<T>` and gets it through its constructor; the route never sees the container:

```dart
CharShellRoute(
  transitionType: const TransitionTypeNone(),
  screenBuilder: (context, state, child) =>
      FeatureScope(name: CardsComponent.scope, register: CardsComponent.register, child: child),
  routes: [
    CharRoute(
      pathInfo: CardsPath.cardsMain,
      screenBuilder: (context, state) => RouteScope<CardsFeedCubit>(
        name: 'cards.feed',
        builder: (context, cubit) => CardsFeedPage(cubit: cubit),
      ),
      routes: [cardDetailsRoute()],
    ),
  ],
)
```

A page gets a component of its own only when it is tied to one entity and two of them can be open at once, such as
the details of a character (`card:<id>`) or a survey (`survey:<id>`). Its scope is a child of the feature scope, so
`CardDetailsCubit` reuses the feature's `LikeCharacterUseCase`:

```dart
RouteScope<CardDetailsCubit>(
  name: CardDetailsComponent.scope(id),
  register: CardDetailsComponent.register,
  builder: (context, cubit) => CardDetailsPage(characterId: id, cubit: cubit),
)
```

A one-screen feature (cyoc, profile) has a single route, so its root route and its page are the same place. When a
scope leaves the tree it is disposed and its cubits are closed. `main` makes the only other lookup:

```dart
void main() {
  final scope = DependencyScope.root(MainComponent.register);
  scope.get<AppLauncher>().run(scope);
}
```

`AppLauncher` receives the logger, preferences, locale settings, router and theme settings through its
constructor, initialises them, and runs the app.

## Navigation

`go_router` behind the `AppNavigator` interface. Each feature exports its routes and route names; the shell mounts
them and owns the navigator keys.

| Path | Screen | Opened by |
|---|---|---|
| `/cards` | feed (tab) | app start, nav bar, `CyocExits.characterCreated` |
| `/cards/:characterId` | character details | feed card tap (`goNamed`) |
| `/settings` | settings (tab) | nav bar |
| `/create-character?cyocSourceParam=…` | character builder | nav bar, feed promo card (`push`) |
| `/survey/:surveyId` | survey | `SurveyLauncher.open(id)` (`push`) |

URLs carry ids only. There is no `extra` and no push-for-result. The survey loads its config by id from the
`SurveyCatalog`, so `/survey/rate_app` works the same from a button, a like, or a deep link.

## Inside a package

Every package uses the same folders, so a cubit, a DI component or a route is in the same place everywhere:

```
lib/
  <package>.dart              barrel: the only public API
  src/
    <package>_feature.dart    routes entry (feature); exits/inputs interfaces next to it
    di/                       <scope>_component.dart, <scope>_module.dart
    route/                    paths and routes
    bloc/<screen>/            cubit or bloc with its state
    pages/<screen>/           the page, its widgets/ (and screens/ for a step flow)
    widgets/                  widgets shared by several pages of the package
    model/                    models; model/event/ for analytics events
    repository/ service/ usecase/ constants/ handler/
```

A repository used by one feature stays in that feature (`cyoc/lib/src/repository/cyoc_suggestions_repository.dart`).
It moves to a domain when a second feature needs it.

## Code rules and the checks behind them

| Rule | Checked by |
|---|---|
| Layer dependencies, no cycles, no unused internal dependencies | `tool/check_deps.py --fail-unused` |
| `get`/`Resolver` only in `di/` folders and once in `main.dart`; no global locator, no lookup through `context` | `tool/check_di_access.py` |
| No top-level functions or variables except `main` | `tool/check_no_top_level.py` |
| No methods that build widgets, no layout or duration literals in widgets, colors only from the palette | `tool/check_ui_code.py` |
| very_good_analysis 6.0.0, formatting at 100 columns | `flutter analyze`, `dart format` |

Two more rules are kept by review: widgets below a page get a slice of state and callbacks, never the cubit; and a
cubit never emits data it has just written, it waits for the domain stream.

Design values come from tokens: `context.appStyle.spacing`, `.radii`, `.durations`, `.text`, and `context.palette`.
A value that belongs to one package lives in its `constants/<package>_dimens.dart` under a name that says what it is
(`toolbarRowHeight`, not `spacing48`).

CI (`.github/workflows/ci.yml`) runs all of the checks above, `flutter analyze` and the tests of the app and every
package.

## Survey kit

The rate-app flow is a JSON config of screens. Handlers run per screen and return `proceed` or `finish`. Only the
survey bloc navigates, and it drops a step whose screen changed while a handler was awaiting, so a double tap or a
close during a slow handler is safe. A feature provides a survey as a `SurveyDefinition` (config loader and
handlers, registered by its own module), and the shell lists it in the `SurveyCatalog`
(`lib/shell/di/survey_catalog_module.dart`).

## Deliberately out of scope

- There are no accounts, so the app scope also plays the role of the session scope.
- Analytics go to a log tracker only.
- English is the only locale; each package keeps its own ARB files.
