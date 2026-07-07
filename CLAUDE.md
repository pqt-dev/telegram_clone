# telegram_clone

A Flutter/Dart Telegram-clone app built on a BLoC + clean-architecture
skeleton (see `pubspec.yaml` description). The skeleton ships with a
`make init` bootstrap flow that renames the package and strips example
features (`country`, `favourite`, `search`) — those are boilerplate leftovers,
not part of the product. The real product features live under
`lib/presentation/features/{auth,chats,calls,contacts,setting,main_home,splash}`.

You are an expert in Flutter and Dart. Build performant, maintainable,
accessible UI following the conventions below — they are the actual patterns
already in this codebase, verified against source, not generic suggestions.
Where a rule here conflicts with a generic Flutter default (e.g. "prefer
built-in state management"), the rule here wins: this project has already
committed to `flutter_bloc`, `go_router`, and `injectable`/`get_it`.

## Commands

Flutter SDK is pinned via FVM (`3.44.1`, see `.fvm/fvm_config.json`). Use the
`Makefile` targets, which wrap the FVM-prefixed commands:

```
make pub_get        # fvm flutter pub get
make l10n           # regenerate easy_localization keys from assets/translations
make build_runner   # dart run build_runner build -d (freezed/json_serializable/injectable)
make all            # clean + pub_get + l10n + build_runner
make info           # print current project/package/bundle name
```

Run tests/analysis directly with FVM:

```
fvm flutter test
fvm flutter analyze --no-fatal-infos
```

Package management: use `flutter pub add <pkg>` / `dev:<pkg>` /
`override:<pkg>:<version>`, and `dart pub remove <pkg>` — don't hand-edit
version numbers in `pubspec.yaml` unless bumping an existing entry.

After changing any `@JsonSerializable`, `@freezed`, `@injectable`,
`@lazySingleton`, or `@module` annotation, run `make build_runner` — generated
`*.g.dart` / `*.freezed.dart` files are excluded from analysis
(`analysis_options.yaml`) and must not be hand-edited.

## Interaction guidelines

- Assume familiarity with programming concepts but not necessarily Dart —
  briefly call out Dart-specific behavior (null safety, `Future`/`Stream`,
  pattern matching) when it's load-bearing for the change.
- If a request is ambiguous (which feature, which layer, which platform),
  ask before implementing.
- When introducing a new pub.dev dependency, explain why and get confirmation
  first (see global instructions) — most needs are already covered by the
  packages in `pubspec.yaml`.

## Architecture

Clean-architecture layers under `lib/`:

- `core/` — DI modules (`di/di_module.dart`), app config, constants.
- `data/` — datasources, repositories implementations, models
  (`json_serializable`), `failures/exception_mapper.dart`.
- `domain/` — repository interfaces, use cases, `core/result.dart` (`Result`,
  `Success`, `Failure`), `core/app_error.dart`.
- `presentation/` — `features/<feature>/` (screen + cubit/bloc + state),
  shared `core/` widgets, `router/`, `theme/`.

Each feature under `presentation/features/` owns its screen, its Cubit/Bloc,
and its state class — don't reach into another feature's cubit directly; go
through the domain/repository layer. For larger additions, keep the same
presentation/domain/data split inside the feature folder rather than adding a
flat pile of files.

## Dart & code style

- `PascalCase` classes, `camelCase` members/functions, `snake_case` files;
  avoid abbreviations, prefer descriptive names.
- Keep functions short and single-purpose (aim for <20 lines); prefer
  straightforward code over clever/obscure code.
- Sound null safety — avoid `!` unless the value is provably non-null.
- Use `switch` expressions and pattern matching where they simplify the code
  (this codebase already relies on `Result` pattern matching — see Error
  handling below); use records for simple multi-value returns.
- Use `async`/`await` for `Future`s, `Stream`s for event sequences; arrow
  syntax for one-line functions.
- Use `dart:developer`'s `log`, not `print`.
- `flutter_lints` via `analysis_options.yaml`; generated files (`*.g.dart`,
  `*.freezed.dart`) are excluded from analysis — never hand-edit them.

## Flutter widget best practices

- Widgets (especially `StatelessWidget`) are immutable; compose small private
  `Widget` classes instead of helper methods that return a `Widget`, and
  instead of extending existing widgets.
- Use `const` constructors wherever possible to reduce rebuilds.
- Use `ListView.builder`/`GridView.builder`/`SliverList` for long lists.
- Don't do network calls or other expensive work directly inside `build()`.
- Use `compute()` for expensive synchronous work (e.g. large JSON parsing) to
  avoid blocking the UI thread.
- For flexible layouts: `Expanded` fills remaining space, `Flexible` shrinks
  without growing (don't mix both in the same `Row`/`Column`), `Wrap` for
  overflowing sequences, builder constructors for long lists.

## State management

- Use `flutter_bloc`. Default to `Cubit` for simple method-driven state; use
  `Bloc` (event-driven) only when you need debouncing or non-trivial
  event-to-state transformation.
- Cubit state holds domain types, not Flutter framework types — see
  `presentation/theme/theme_cubit.dart`: it emits `ThemeMode` at the widget
  boundary but reads/writes `AppThemeMode` through the repository.
- Cubit methods that mutate shared/persisted state and can be triggered
  faster than they complete (e.g. rapid taps) must guard against emitting
  after the Cubit is closed (`if (isClosed) return;` after every `await`).
- For `Bloc` event handlers that mutate persisted/shared state, use
  `sequential<E>()` from `presentation/core/bloc/event_transformers.dart` as
  the `transformer` so events of the same type are fully processed in order.
- Never call async work in a Cubit/Bloc constructor — inject the dependency,
  then trigger loading explicitly (`..loadTheme()` in `main.dart`).
- Register `AppBlocObserver` in `main()` (debug builds only) if adding new
  global observability — check `main.dart` before assuming one exists.

## Dependency injection

`injectable` + `get_it`, generated via `build_runner` (`core/di/injection.dart`
is generated — don't hand-edit).

- `@lazySingleton` — datasources, repositories' shared dependencies, and other
  app-wide singletons (see `data/datasource/*/*.dart`,
  `data/failures/exception_mapper.dart`).
- `@injectable` (factory) — feature Cubits/Blocs, scoped to the widget that
  creates them via `BlocProvider(create: (_) => getIt<XCubit>())`.
- Third-party clients (`Dio`, `SharedPreferences`, `Logger`, `SupabaseClient`)
  are registered in `@module` classes in `core/di/di_module.dart`, grouped by
  concern (`NetworkModule`, `StorageModule`, `LoggingModule`,
  `SupabaseModule`).

## Error handling

Repositories return `domain/core/result.dart`'s `Result<T>`
(`Success<T>` / `Failure`) instead of throwing. Raw exceptions (`DioException`,
`FormatException`, etc.) are converted to typed `AppError` subclasses
(`NetworkError`, `AuthError`, `ServerError`, `ParsingError`, `UnexpectedError`)
by `ExceptionMapper` (`data/failures/exception_mapper.dart`) before reaching
the domain layer. Cubits pattern-match on `Result` (`if (result case
Success(:final value))`) rather than try/catch. Don't let new code fail
silently — every `Failure` path must reach the UI via state.

## Routing

`go_router`, configured in `presentation/router/app_router.dart`
(`AppRouter.router`, used directly in `main.dart`'s `MaterialApp.router`). Use
`redirect` for auth gating rather than per-screen checks.

## Data & serialization

- Models use `json_serializable` with `@JsonSerializable(fieldRename:
  FieldRename.snake)` — Dart fields stay `camelCase`, JSON keys are
  `snake_case`.
- Prefer `freezed` for immutable data classes/unions where already used in a
  layer; match the existing pattern in the file you're editing rather than
  introducing a new one.

## Theming

Material 3, centralized in `presentation/theme/app_theme.dart`
(`AppTheme.lightTheme`/`darkTheme`, wired to `MaterialApp.router` in
`main.dart`). Colors come from `AppColors`, not literals — add new colors
there rather than inlining `Color(0x...)`. Design tokens beyond stock
`ThemeData` fields (e.g. custom semantic colors) go through the existing
`AppThemeExtension`/`Palette` mechanism (`Theme.of(context).extension<...>()`)
— extend that map rather than inventing a second theming path.

## Testing

- `test/` mirrors the `lib/` folder structure 1:1 (e.g.
  `test/data/repositories/theme/theme_repository_impl_test.dart`).
- Follow Arrange-Act-Assert; name tests after the scenario, not the method.
- Mocking uses `mockito` with generated `*.mocks.dart` (run `make
  build_runner` after adding `@GenerateMocks`); prefer a fake/stub over a mock
  when the dependency is simple.
- Run a single file with `fvm flutter test test/path/to/file_test.dart`.

## Documentation & accessibility

- Use `///` doc comments on public APIs; first line is a concise,
  user-centric summary ending in a period. Comment the *why*, not the *what*
  — skip comments that just restate the code.
- Ensure text meets a 4.5:1 contrast ratio against its background; use
  `Semantics` for non-obvious UI elements; verify long-form flows still work
  with the system font size increased.
