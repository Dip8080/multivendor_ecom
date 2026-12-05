import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:multivendor_ecom/core/config/api_endpoints.dart';
import 'package:multivendor_ecom/core/config/app_config.dart';
import 'package:multivendor_ecom/core/network/dio_client.dart';
import 'package:multivendor_ecom/core/storage/token_storage.dart';
import 'package:multivendor_ecom/core/widgets/app_buttons.dart';
import 'package:multivendor_ecom/main.dart';
import 'package:multivendor_ecom/routes/app_routes.dart';

import 'auth_test_helpers.dart';

class _JourneyHttpAdapter implements HttpClientAdapter {
  _JourneyHttpAdapter(this._onRequest);

  final Future<ResponseBody> Function(RequestOptions options) _onRequest;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _onRequest(options);
  }
}

ResponseBody _json(Map<String, dynamic> data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: const {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

String _validJwt() {
  final exp =
      (DateTime.now().add(const Duration(minutes: 10)).millisecondsSinceEpoch ~/
          1000);
  final h = base64Url.encode(utf8.encode('{"alg":"HS256"}'));
  final p = base64Url.encode(utf8.encode('{"exp":$exp}'));
  return '$h.$p.sig';
}

void _registerTestCoreDependencies({
  required TestInMemoryTokenStorage storage,
  required Future<ResponseBody> Function(RequestOptions options) onHttp,
}) {
  final baseOptions = BaseOptions(baseUrl: AppConfig.baseUrl);
  final dio = Dio(baseOptions)..httpClientAdapter = _JourneyHttpAdapter(onHttp);
  final refreshDio = Dio(baseOptions)
    ..httpClientAdapter = _JourneyHttpAdapter(onHttp);

  Get.put<TokenStorage>(storage, permanent: true);
  Get.put<DioClient>(
    DioClient(
      tokenStorage: storage,
      onSessionExpired: () => Get.offAllNamed<void>(AppRoutes.login),
      dio: dio,
      refreshDio: refreshDio,
    ),
    permanent: true,
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    Get.reset();
  });

  group('End-to-End Authentication User Journeys', () {
    testWidgets(
      'Journey 1: Splash -> Login (401 error -> 200 user) -> UserShell + middleware guard',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage();
        var loginCalls = 0;

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authLogin) {
              loginCalls++;
              final body = options.data as Map<String, dynamic>;
              if (body['password'] == 'wrongpass') {
                return _json(
                  {
                    'success': false,
                    'message': 'Invalid email or password',
                    'errorCode': 'UNAUTHORIZED',
                  },
                  statusCode: 401,
                );
              }
              return _json(
                sampleLoginEnvelope(
                  role: 'user',
                  accessToken: _validJwt(),
                  refreshToken: 'refresh-user',
                ),
              );
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.login);

        // Attempt invalid credentials
        await tester.enterText(
          find.byType(TextFormField).at(0),
          'carol@marketplace.demo',
        );
        await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');
        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Log in'));
        await tester.pumpAndSettle();

        expect(find.text('Invalid email or password'), findsOneWidget);
        expect(storage.cachedAccessToken, isNull);

        // Correct password -> enters UserShell
        await tester.enterText(find.byType(TextFormField).at(1), 'Demo@12345');
        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Log in'));
        await tester.pumpAndSettle();

        expect(loginCalls, 2);
        expect(Get.currentRoute, AppRoutes.userShell);
        expect(storage.cachedUserRole, 'user');
        expect(storage.cachedRefreshToken, 'refresh-user');

        // RoleMiddleware blocks user from entering AdminShell
        Get.toNamed<void>(AppRoutes.adminShell);
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.userShell);
      },
    );

    testWidgets(
      'Journey 2: Login -> Register -> Back -> Register 201 -> UserShell',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage();
        Map<String, dynamic>? registerPayload;

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authRegister) {
              registerPayload = options.data as Map<String, dynamic>;
              return _json(
                sampleLoginEnvelope(
                  role: 'user',
                  accessToken: _validJwt(),
                  refreshToken: 'refresh-new-user',
                ),
                statusCode: 201,
              );
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();

        await tester.tap(find.text('New to Bazaarly? Create an account'));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.register);

        await tester.tap(find.text('Already have an account? Log in'));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.login);

        await tester.tap(find.text('New to Bazaarly? Create an account'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).at(0), 'Student One');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'student@example.com',
        );
        await tester.enterText(find.byType(TextFormField).at(2), 'Example123');
        await tester.tap(
          find.widgetWithText(AppPrimaryButton, 'Create account'),
        );
        await tester.pumpAndSettle();

        expect(registerPayload, {
          'name': 'Student One',
          'email': 'student@example.com',
          'password': 'Example123',
          'role': 'user',
        });
        expect(Get.currentRoute, AppRoutes.userShell);
        expect(storage.cachedRefreshToken, 'refresh-new-user');
      },
    );

    testWidgets(
      'Journey 3: Stored admin session bootstraps GET /auth/me -> AdminShell',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage(
          accessToken: _validJwt(),
          refreshToken: 'refresh-admin',
          userRole: 'user',
        );

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authMe) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Current user',
                'data': sampleUserJson(role: 'admin'),
              });
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.adminShell);
        expect(storage.cachedUserRole, 'admin');
      },
    );

    testWidgets(
      'Journey 4: Network error on Splash shows retry and recovers cleanly',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage(
          accessToken: _validJwt(),
          refreshToken: 'refresh-user',
        );
        var attempt = 0;

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            attempt++;
            if (attempt == 1) {
              throw DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              );
            }
            return _json({
              'success': true,
              'statusCode': 200,
              'message': 'Current user',
              'data': sampleUserJson(role: 'user'),
            });
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.splash);
        expect(find.text('Something went wrong'), findsOneWidget);
        expect(find.text('Log in with another account'), findsOneWidget);

        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Try again'));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.userShell);
      },
    );

    testWidgets(
      'Journey 5: Compact 375x667 viewport renders all 4 Auth screens without overflow',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(375, 667));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final storage = TestInMemoryTokenStorage();
        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authForgotPassword) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Email sent',
              });
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('New to Bazaarly? Create an account'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Already have an account? Log in'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Forgot password?'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'carol@marketplace.demo',
        );
        await tester.tap(
          find.widgetWithText(AppPrimaryButton, 'Send reset link'),
        );
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.checkInbox);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
