# antsf_flutter_corekit

A comprehensive Flutter core package providing theme management, network handling, secure storage, and UI extensions optimized for Indonesian Flutter apps.

> Formerly `flutter_corekit` (renamed in 4.0.0) and `flutter_core` (renamed in
> 2.0.0). Both names are unavailable on pub.dev.

[![pub.dev](https://img.shields.io/pub/v/antsf_flutter_corekit.svg)](https://pub.dev/packages/antsf_flutter_corekit)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## Features

- **Theme Management** — light/dark mode with persistence, Material 3, custom color schemes, typography that follows the OS text scale (Google Fonts Inter)
- **Network Layer** — Dio-based HTTP client with automatic retry (exponential backoff), token refresh, connectivity pre-flight, structured error hierarchy
- **Secure Storage** — flutter_secure_storage wrapper with box namespacing, type-safe API, and `Map<String, dynamic>` support
- **Extensions** — 20+ extension files for `DateTime`, `num`, `String`, `Color`, `Uri`, `BuildContext`, navigation, dialogs, UI layout, streams, and more
- **Widgets** — `Tappable` (ripple/opacity/scale tap feedback) and `AnimatedCounter`
- **Form Validation** — dependency-free `FormInput<T>` pattern with ready-made validators (email, password, username, OTP, Indonesian phone)
- **App Flavors** — typed per-environment config resolver (`AppFlavor`/`AppFlavorEnv`)
- **BlurHash** — pure-Dart encode/decode, no image-decoding dependency
- **Result Type** — lightweight `Result<T, Failure>` with `Success`/`Error`, `when`/`map`, and a `Failure` hierarchy for clean, try-catch-free error handling
- **Indonesian Locale** — built-in Rupiah formatting, Indonesian date formats, phone number utilities

## Getting Started

Add the package from pub.dev:

```bash
flutter pub add antsf_flutter_corekit
```

or in `pubspec.yaml`:

```yaml
dependencies:
  antsf_flutter_corekit: ^5.0.0
```

Import everything from one place:

```dart
import 'package:antsf_flutter_corekit/antsf_flutter_corekit.dart';
```

### Migrating from 4.x to 5.0

All sizes are now plain Flutter logical pixels; nothing is scaled to a 375x812
design any more, and `flutter_screenutil` is no longer a dependency.

1. Remove `ScreenUtilWrapper` and use its child directly. It still compiles, but
   is deprecated and only returns `child`.
2. Replace your own `16.w`, `16.h`, `16.r` and `16.sp` with `16`, and remove
   `.scaled`.
3. Still need `.w`/`.h`/`.sp`/`.r`? Add `flutter_screenutil` to your own
   `pubspec.yaml`, import it, and add your own `ScreenUtilInit`. The corekit
   wrapper no longer initializes ScreenUtil.

`.spacing*`, `.padding*` (value x 16) and `.radius*`, `.cornerRadius`
(value x 10) keep their names and units. Adapt to tablets and landscape in your
app with breakpoints.

## Usage

### Accessible widgets

Added in 3.2.0:

| Family | Public API |
|---|---|
| Actions | `CoreButton`, `CoreButtonVariant`, `CoreIconButton` |
| Forms | `CoreTextField`, `CorePasswordField`, `CoreTextFieldVariant`, `CoreSearchDropdown` |
| Choices | `CoreChoiceGroup<T>`, `CoreChoice<T>`, `CoreCheckboxOption`, `CoreChoiceSelection`, `CoreChoicePresentation` |
| Modals | `CoreDialog`, `CoreBottomSheet` |
| Feedback | `CoreNotice`, `CoreSnackbar`, `CoreNoticeTone`, `CoreStatusBadge` |
| State | `CoreStateView`, `CoreStateKind` |

Widgets inherit `ThemeData`, `ColorScheme` and `TextTheme` exclusively through
the `context.*` extensions — no widget calls `Theme.of(context)` or
`MediaQuery.of(context)` directly. Controls grow with text scaling instead of
fixing their maximum height; touch targets are at least 48px. Loading buttons
display only a centered 16px circular spinner (stroke 1), preserve their
normal footprint and accessible action label, and disable repeat actions.
Reduced-motion settings are respected. Ordinary `CoreTextField`s keep
input and hint to one line with ellipsis; multiline input opts into
`CoreTextFieldVariant.textarea`; `showClearButton` adds an optional clear
affordance. Modal sheets render a compact Material 3 drag-handle pill
(32×4dp, `onSurfaceVariant` at 40% opacity, 16dp padding, no separate touch
target) above the one-row title/close header, fit short content instead of
filling the screen, and drop the handle entirely rather than shrink it on a
sheet too short to also guarantee the close button's own 48dp touch target.

```dart
CoreButton(label: 'Simpan', onPressed: onSave, isLoading: isSaving);
CorePasswordField(
  controller: passwordController,
  showLabel: 'Tampilkan password',
  hideLabel: 'Sembunyikan password',
);
CoreChoiceGroup<String>(
  presentation: CoreChoicePresentation.chips,
  selection: CoreChoiceSelection.multiple,
  choices: const [CoreChoice(value: 'active', label: 'Aktif')],
  selectedValues: selectedValues,
  onChanged: onSelectionChanged,
);
await CoreBottomSheet.show<void>(
  context,
  title: 'Filter',
  child: filterContent,
);
```

The application owns selection, callbacks, controllers/focus nodes, validation,
networking and notification queue/route lifecycle. `CorePasswordField` can use
local visibility or caller-controlled `obscureText` plus `onToggleObscure`, but
always disables suggestions/autocorrect even when revealed. Modal surfaces are
actual package-owned composition, not merely renamed Material helpers. See
[the design and verification contract](doc/features/accessible-core-widgets.md).

### Theme Setup

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeProvider.instance.loadThemeMode();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeProvider.instance,
      builder: (context, _) => MaterialApp(
        // ThemeProvider exposes a single already-resolved theme; toggle it with
        // ThemeProvider.instance.toggleTheme() / setDarkMode(bool).
        theme: ThemeProvider.instance.currentTheme,
        home: const HomePage(),
      ),
    );
  }
}
```

### Network Requests

```dart
final client = DioClient(
  baseUrl: 'https://api.example.com',
  retryOptions: const RetryOptions(maxAttempts: 3),
  refreshToken: (dio) async {
    final res = await dio.post('/auth/refresh');
    return res.data['accessToken'];
  },
);

client.setAuthToken('your_token');

// All methods return ApiResponse<T> — no try-catch needed
final result = await client.get('/users/me',
  fromJson: (data) => User.fromJson(data),
);
result.when(
  onSuccess: (user) => print(user?.name),
  onFailure: (err) => print(err.message),
);

// GET with 5-minute in-memory cache
final users = await client.get('/users',
  fromJson: (data) => (data as List).map(User.fromJson).toList(),
  cacheTtl: const Duration(minutes: 5),
);

// POST / PUT / PATCH — use `body:` for request payload
final created = await client.post('/users',
  body: {'name': 'Andi', 'email': 'andi@example.com'},
  fromJson: (data) => User.fromJson(data),
);

// DELETE — response body optional
final deleted = await client.delete('/users/123');
if (deleted.isSuccessful) print('User deleted');

// Cache management
client.invalidateCache('/users');
client.clearCache();
```

### Session, cache, and diagnostic contracts

- Change identity through `setAuthToken`, `clearAuthToken`, or the header
  management methods. They invalidate the managed session and its GET cache.
  In-flight requests cannot retry after an identity change, including during
  backoff, and late successful GET/POST/PUT/PATCH/DELETE completions become
  cancellation failures rather than returning data from the previous session.
  Old request credentials are never silently replaced with a different account.
- Refresh is coalesced within one session and recovers after synchronous or
  asynchronous callback failures. A delayed 401 using that session's previous
  token replays at most once with the already-refreshed token, without another
  refresh. An explicit per-request `Authorization` header opts out of managed
  refresh even if its value equals the global header. Requests and downloads
  with explicit credentials still respect managed logout/account-switch barriers.
- GET cache keys include effective URI/query, headers, extra context, response
  settings, session, and transformer epoch. Unknown/custom interceptors,
  transformers, encoders/decoders, or validation callbacks bypass the cache.
  Only exact `FusedTransformer` and exact `SyncTransformer` with unmodified
  standard JSON callbacks are cache-safe; subclasses and
  `BackgroundTransformer` conservatively bypass it. Transformer replacement
  or observed unsafe configuration clears old entries and prevents an older
  in-flight response from repopulating that cache context. Mutating exposed Dio
  state between requests without using managed identity methods is not a
  substitute for session invalidation.
- An already-cancelled GET `CancelToken` produces `CancelledException` on both
  cache hits and misses, without invoking the adapter.
- Built-in HTTP/retry/client diagnostics omit URI, credential headers,
  payload values, raw exception messages, and raw exception stacks. Retry logs
  contain attempt/delay metadata; client failure logs contain fixed event text.
  Diagnostic logger failures are best-effort and do not replace network
  outcomes. Custom interceptors/loggers must enforce their own privacy policy.
  `download` remains `Future<void>` and throws a `NetworkException` on failure;
  unlike the JSON request methods, it does not return `ApiResponse`.

### Debounce lifecycle

`stream.debounce(duration)` flushes the last pending value before source done,
including a pending `null`. Source errors flush pending data and preserve their
error/stack before allowing subsequent events. Cancelling the last listener
synchronously makes the broadcast pipeline terminal, discards pending data,
and cancels the source once. Immediate later listeners receive done without
waiting for asynchronous source cancellation or resubscribing. A source
cancellation failure is reported once, with its original stack, to the Zone in
which the debounce pipeline was created; it does not reopen the stream.

### Secure Storage

> `SecureStorage` is encrypted (flutter_secure_storage) — use it for small
> sensitive values (tokens, keys), not as a general app database. Bulk helpers
> read/decrypt all keys, and the web has no OS keychain.

```dart
final storage = SecureStorage();

// Store and retrieve typed values
await storage.set<String>('auth', 'token', 'eyJhbGci...');
await storage.set<bool>('settings', 'darkMode', true);
await storage.set<Map<String, dynamic>>('user', 'profile', {'name': 'Andi'});

final token = await storage.get<String>('auth', 'token');
final profile = await storage.get<Map<String, dynamic>>('user', 'profile');

// Get all values in a box
final allSettings = await storage.getAllValues<bool>('settings');

// Clear entire box
await storage.clearBox('auth');
```

### Extensions

#### DateTime (Indonesian locale)

```dart
DateTime.now().toIndonesianDate()        // "26 Juni 2025"
DateTime.now().toShortMonthName()        // "26 Jun 2025"
DateTime.now().toIndonesianDateWithDay() // "Kamis, 26 Juni 2025"
DateTime.now().toTime()                  // "14:30"
DateTime.now().toIsoDate()               // "2025-06-26"
```

#### Numbers (Rupiah)

```dart
60000.toRupiah()          // "Rp 60.000"
1500000.toShortRupiah()   // "Rp 1,5jt"
6500.toK()                // "6,5K"
```

#### Strings

```dart
'john.doe@example.com'.maskEmail()      // "jxxxxxxx@xxxxple.com"
'081234567890'.maskPhoneNumber()         // "xxxxxxxxx890"
'081234567890'.formatPhoneNumber()       // "62 812 3456 7890"
'hello world'.capitalizeWords           // "Hello World"
'test@email.com'.isValidEmail           // true
'08123456789'.isValidIndonesianPhone    // true
```

#### Context (dialogs, navigation, UI)

```dart
// Dialogs
context.showLoadingDialog(message: 'Memuat...');
context.showErrorAlert('Terjadi kesalahan');
context.showSuccessAlert('Berhasil disimpan');
final confirmed = await context.showConfirmationDialog(
  message: 'Hapus data ini?',
  confirmText: 'Ya',
  cancelText: 'Tidak',
);
await context.showIndonesianDatePicker();

// Navigation
context.push(const NextPage());
context.pushReplacement(const HomePage());
context.back();

// Screen info
context.screenWidth
context.isTablet
context.isKeyboardVisible
context.isDarkMode
```

#### Layout & UI

```dart
// Spacing (multiples of kPadding = 16)
1.spacing        // SizedBox(16x16)
2.spacingHeight  // SizedBox(height: 32)
1.padding        // EdgeInsets.all(16)
1.paddingHorizontal // EdgeInsets.symmetric(horizontal: 16)
0.5.radius       // BorderRadius.circular(5)
```

#### Streams

```dart
searchController.stream
  .debounce(const Duration(milliseconds: 300))   // wait 300ms of silence
  .throttle(const Duration(milliseconds: 500))   // emit at most once per 500ms
```

### Result Type

```dart
// Clean error handling without try-catch
FutureResult<User> getUser(String id) async {
  final response = await _api.get('/users/$id');
  if (response.isSuccessful) {
    return Success(User.fromJson(response.data));
  }
  return const Error(NetworkFailure(message: 'Not found'));
}

// Usage
final result = await getUser('123');
result.when(
  onSuccess: (user) => print('Hello ${user.name}'),
  onFailure: (f) => print('Error: ${f.message}'),
);

// Transform
final name = result.map((user) => user.name);
```

### Additional Utilities

```dart
// Hex color <-> Color
final c = '#FF5733'.toColor();      // Color, null if invalid
final hex = c!.toHex();             // '#FFFF5733'

// Bare-host URI -> https://
Uri.parse('example.com').withScheme; // https://example.com

// Secure random UUID v4
final id = uuid.v4();

// Relative time
DateTime.now().subtract(const Duration(minutes: 5)).timeAgo(); // '5 minutes ago'

// Tap feedback + animated counter widgets
Tappable(
  feedback: TappableFeedback.scale,
  onTap: () {},
  child: const Card(child: Text('Press me')),
);
AnimatedCounter(count: likeCount, builder: (context, value) => Text('$value'));

// Debounce
final debouncer = Debouncer(milliseconds: 300);
onChanged: (q) => debouncer.run(() => search(q));

// Duration shorthand
await Future.delayed(300.ms);

// Dependency-free form validation
final email = EmailInput.dirty('not-an-email');
email.isValid; // false
email.error;   // 'Email is not valid'

// Per-flavor config
final flavor = AppFlavor(
  env: AppFlavorEnv.production,
  values: {'baseUrl': 'https://api.example.com'},
);
final baseUrl = flavor.require<String>('baseUrl');

// BlurHash (pure-Dart, no image-decoding dependency)
final hashString = BlurHash.encode(rgbaPixels, width: 32, height: 32);
final decodedPixels = BlurHash.decode(hashString, width: 32, height: 32);
```

## API Reference

### Error model
Every error is a `Failure`. `NetworkException` and its subtypes **extend**
`Failure`, so network and domain errors share one type. Bridge an `ApiResponse`
to a `Result<T?, Failure>` with `apiResponse.toResult()`.

`NetworkException` types: `NetworkTimeoutException`, `NoInternetConnectionException`,
`UnauthorizedException`, `ForbiddenException`, `NotFoundException`,
`ConflictException`, `TooManyRequestsException`, `InternalServerErrorException`,
`BadGatewayException`, `ServiceUnavailableException`, `GatewayTimeoutException`,
`CancelledException`, `UnknownNetworkException`.

Plain `Failure` types: `ServerFailure`, `NetworkFailure`, `CacheFailure`,
`AuthFailure`, `ValidationFailure`, `GenericFailure`.

### RetryOptions

```dart
const RetryOptions(
  maxAttempts: 3,              // default
  baseDelayMs: 1000,           // default
  maxDelayMs: 10000,           // default
  useExponentialBackoff: true, // default
  useJitter: true,             // default — spreads retries to avoid a herd
  retryableStatusCodes: [408, 500, 502, 503, 504],  // default
  retryableMethods: {'GET', 'HEAD', 'OPTIONS'},     // default (idempotent only)
)
```

By default only idempotent methods are retried. To retry a specific
non-idempotent request, pass `Options(extra: {'retry': true})`.

## Dependencies

| Package | Purpose |
|---|---|
| `dio` | HTTP client |
| `connectivity_plus` | Network connectivity |
| `flutter_secure_storage` | Encrypted storage (`SecureStorage`) |
| `google_fonts` | Inter font family (internal; not re-exported) |
| `intl` | Locale-aware formatting (internal; not re-exported) |
| `logger` | Structured logging |
| `uuid` | Secure random UUID generation (`uid.dart`) |
| `timeago` | Relative-time formatting (`TimeAgoExt`) |

## Contributing

Pull requests are welcome. Please open an issue first to discuss major changes.

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

[MIT](LICENSE)
