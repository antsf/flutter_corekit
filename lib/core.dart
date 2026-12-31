/// Exports core functionalities, services, and UI utilities for Flutter applications.
///
/// This library serves as the main entry point for the `antsf_flutter_corekit` package.
/// It provides the [FlutterCorekit] class for initializing essential services like
/// networking and storage.
///
/// ## Usage
///
/// Before using any services from this package, you must initialize [FlutterCorekit]:
///
/// ```dart
/// import 'package:antsf_flutter_corekit/antsf_flutter_corekit.dart';
/// import 'package:flutter/material.dart';
///
/// void main() async {
///   // Ensure Flutter bindings are initialized for async operations before runApp.
///   WidgetsFlutterBinding.ensureInitialized();
///
///   // Initialize Flutter Core services (e.g., network, storage).
///   await FlutterCorekit.initialize(baseUrl: 'https://api.example.com');
///
///   runApp(MyApp());
/// }
/// ```
library;

import 'package:dio/dio.dart' show Dio, Interceptor;
import 'package:flutter/material.dart';
import 'package:antsf_flutter_corekit/src/storage/secure_storage.dart';
import 'package:logger/logger.dart';

import 'src/network/dio_client.dart';
import 'src/services/connectivity_service.dart';

/// Main class for initializing and accessing core functionalities of the Flutter Core package.
///
/// This class provides static methods to initialize services like networking
/// ([dioClient]) and secure storage ([secureStorage]).
///
/// The [initialize] method **must** be called before accessing any services.
///
/// Accessing services before initialization will result in a [LateInitializationError].
class FlutterCorekit {
  static bool _isInitialized = false;
  static int _lifecycleGeneration = 0;
  static Future<void>? _initialization;
  static _CoreServices _services = _CoreServices();
  static DioClient? _initializingClient;

  /// Available after initialization completes. Access before initialization,
  /// after failure, and after reset throws a [LateInitializationError].
  static DioClient get dioClient => _services.dioClient;

  /// Available after initialization completes. Access before initialization,
  /// after failure, and after reset throws a [LateInitializationError].
  static SecureStorage get secureStorage => _services.secureStorage;

  /// Initializes storage, networking and the initial connectivity check.
  /// Concurrent callers share one Future and the first caller's options win;
  /// initialized calls are no-ops. Failures publish no partial services and
  /// permit retry. Reset invalidates in-flight work with [StateError], never
  /// publishing stale services. Timeouts are in milliseconds.
  static Future<void> initialize({
    required String baseUrl,
    int connectTimeout = 30000,
    int receiveTimeout = 30000,
    bool enableLogging = true,
    Interceptor? interceptor,
    Future<String?> Function(Dio)? refreshToken,
  }) {
    if (_isInitialized) return Future<void>.value();
    final active = _initialization;
    if (active != null) return active;
    final pending = _initializeServices(
      generation: _lifecycleGeneration,
      baseUrl: baseUrl,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      enableLogging: enableLogging,
      interceptor: interceptor,
      refreshToken: refreshToken,
    );
    _initialization = pending;
    void clearPending() {
      if (identical(_initialization, pending)) _initialization = null;
    }

    pending.then<void>((_) => clearPending(),
        onError: (Object error, StackTrace stack) => clearPending());
    return pending;
  }

  static Future<void> _initializeServices({
    required int generation,
    required String baseUrl,
    required int connectTimeout,
    required int receiveTimeout,
    required bool enableLogging,
    required Interceptor? interceptor,
    required Future<String?> Function(Dio)? refreshToken,
  }) async {
    final storage = SecureStorage();
    DioClient? client;
    try {
      await storage.init();
      _checkGeneration(generation);
      client = DioClient(
        baseUrl: baseUrl,
        connectTimeoutMs: connectTimeout,
        receiveTimeoutMs: receiveTimeout,
        enableLogging: enableLogging,
        logger: Logger(
            printer: PrettyPrinter(
          methodCount: 0,
          colors: true,
          printEmojis: true,
          dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
        )),
        interceptor: interceptor,
        refreshToken: refreshToken,
      );
      _initializingClient = client;
      await ConnectivityService.instance.hasConnection();
      _checkGeneration(generation);
      _services = _CoreServices.ready(client, storage);
      _isInitialized = true;
    } catch (_) {
      client?.clearAuthToken();
      client?.dioInstance.close(force: true);
      rethrow;
    } finally {
      if (identical(_initializingClient, client)) _initializingClient = null;
    }
  }

  static void _checkGeneration(int generation) {
    if (generation != _lifecycleGeneration) {
      throw StateError('FlutterCorekit initialization invalidated by reset.');
    }
  }

  /// Invalidates pending initialization, clears auth/cache and closes the
  /// owned Dio client. Services become unavailable until initialize completes
  /// again. A stale initialize Future fails with [StateError] when its pending
  /// dependency finishes; it cannot overwrite the replacement lifecycle.
  /// Persisted user data and shared theme services are not cleared.
  static Future<void> resetInitialization() async {
    final published = _isInitialized ? _services.dioClient : null;
    final initializing = _initializingClient;
    _lifecycleGeneration++;
    _initialization = null;
    _initializingClient = null;
    _services = _CoreServices();
    _isInitialized = false;
    for (final client in {published, initializing}.whereType<DioClient>()) {
      client.clearAuthToken();
      client.dioInstance.close(force: true);
    }
  }
}

class _CoreServices {
  _CoreServices();
  _CoreServices.ready(this.dioClient, this.secureStorage);
  late final DioClient dioClient;
  late final SecureStorage secureStorage;
}

/// Returns [child] unchanged; kept only so existing apps keep compiling.
///
/// The package uses plain Flutter logical pixels, so no setup is needed. This
/// widget does **not** initialize ScreenUtil: an app that still uses
/// `.w`/`.h`/`.sp`/`.r` must depend on the ScreenUtil package and add its own
/// `ScreenUtilInit`.
@Deprecated('No longer needed: use the child directly. '
    'Will be removed in a future major release.')
class ScreenUtilWrapper extends StatelessWidget {
  /// The widget returned by [build].
  final Widget child;

  /// Ignored.
  final Size designSize;

  /// Ignored.
  final bool minTextAdapt;

  /// Ignored.
  final bool splitScreenMode;

  /// Creates a [ScreenUtilWrapper]. Every parameter except [child] is ignored.
  const ScreenUtilWrapper({
    super.key,
    required this.child,
    this.designSize = const Size(375, 812),
    this.minTextAdapt = true,
    this.splitScreenMode = true,
  });

  @override
  Widget build(BuildContext context) => child;
}
