import 'dart:convert';

import 'package:dio/dio.dart' as dio;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:multivendor_ecom/core/bindings/initial_binding.dart';
import 'package:multivendor_ecom/core/config/app_config.dart';
import 'package:multivendor_ecom/core/domain/errors/failure.dart';
import 'package:multivendor_ecom/core/network/dio_client.dart';
import 'package:multivendor_ecom/core/network/exceptions/dio_error_mapper.dart';
import 'package:multivendor_ecom/core/network/models/api_response_model.dart';
import 'package:multivendor_ecom/core/storage/jwt_decoder.dart';
import 'package:multivendor_ecom/core/storage/token_storage.dart';
import 'package:multivendor_ecom/core/utils/formatters.dart';
import 'package:multivendor_ecom/main.dart';
import 'package:multivendor_ecom/routes/app_routes.dart';
import 'package:multivendor_ecom/routes/middlewares/auth_middleware.dart';
import 'package:multivendor_ecom/routes/middlewares/role_middleware.dart';

class _InMemoryTokenStorage implements TokenStorage {
  String? _access;
  String? _refresh;
  String? _role;

  @override
  String? get cachedAccessToken => _access;

  @override
  String? get cachedRefreshToken => _refresh;

  @override
  String? get cachedUserRole => _role;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
    _role = null;
  }

  @override
  Future<String?> getAccessToken() async => _access;

  @override
  Future<String?> getRefreshToken() async => _refresh;

  @override
  Future<String?> getUserRole() async => _role;

  @override
  Future<void> hydrate() async {}

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    String? userRole,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
    if (userRole != null) _role = userRole;
  }

  @override
  Future<void> saveUserRole(String role) async {
    _role = role;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    Get.reset();
  });

  test('InitialBinding registers TokenStorage and DioClient', () {
    final storage = _InMemoryTokenStorage();
    InitialBinding(tokenStorage: storage).dependencies();

    expect(Get.isRegistered<TokenStorage>(), isTrue);
    expect(Get.isRegistered<DioClient>(), isTrue);
    expect(Get.find<TokenStorage>(), same(storage));
  });

  test('JwtDecoder detects expiry threshold accurately', () {
    String makeJwt(int expSeconds) {
      final header = base64Url.encode(utf8.encode('{"alg":"HS256"}'));
      final payload = base64Url.encode(utf8.encode('{"exp":$expSeconds}'));
      return '$header.$payload.sig';
    }

    final soon = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 10;
    final later = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 600;

    expect(JwtDecoder.isExpiringSoon(makeJwt(soon)), isTrue);
    expect(JwtDecoder.isExpiringSoon(makeJwt(later)), isFalse);
    expect(JwtDecoder.isExpiringSoon('invalid'), isTrue);
  });

  test('DioErrorMapper maps API error envelope to typed Failure', () {
    final dioError = dio.DioException(
      requestOptions: dio.RequestOptions(path: '/orders'),
      type: dio.DioExceptionType.badResponse,
      response: dio.Response(
        requestOptions: dio.RequestOptions(path: '/orders'),
        statusCode: 403,
        data: {
          'success': false,
          'message': 'Forbidden!',
          'errorCode': 'FORBIDDEN',
        },
      ),
    );

    final failure = DioErrorMapper.map(dioError);
    expect(failure, isA<ForbiddenFailure>());
    expect(failure.message, 'Forbidden!');
    expect(failure.errorCode, 'FORBIDDEN');
  });

  test('ApiResponseModel parses pagination meta with singular totalPage', () {
    final parsed = ApiResponseModel<List<dynamic>>.fromJson(
      {
        'success': true,
        'statusCode': 200,
        'message': 'OK',
        'meta': {'page': 1, 'limit': 10, 'total': 12, 'totalPage': 2},
        'data': const [],
      },
      (raw) => raw as List<dynamic>,
    );

    expect(parsed.success, isTrue);
    expect(parsed.meta?.totalPage, 2);
    expect(parsed.meta?.toEntity().hasNextPage, isTrue);
  });

  test('Formatters resolves relative image URLs and USD amounts', () {
    expect(
      Formatters.resolveImageUrl('/uploads/products/mug.png'),
      '${AppConfig.serverUrl}/uploads/products/mug.png',
    );
    expect(Formatters.usd(12.5), '\$12.50');
  });

  testWidgets('BazaarlyApp launches with GetMaterialApp and registers DI',
      (WidgetTester tester) async {
    final storage = _InMemoryTokenStorage();
    await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
    await tester.pumpAndSettle();

    expect(find.text('Bazaarly'), findsWidgets);
    expect(find.text('Clean Architecture foundation initialized.'), findsOneWidget);
    expect(Get.isRegistered<TokenStorage>(), isTrue);
    expect(Get.isRegistered<DioClient>(), isTrue);
    expect(Get.currentRoute, AppRoutes.splash);
  });

  test('AuthMiddleware and RoleMiddleware enforce auth and admin role', () async {
    final storage = _InMemoryTokenStorage();
    final authMiddleware = AuthMiddleware();
    final roleMiddleware = RoleMiddleware();

    expect(authMiddleware.redirect(AppRoutes.checkout)?.name, AppRoutes.login);
    expect(roleMiddleware.redirect(AppRoutes.adminShell)?.name, AppRoutes.login);

    Get.put<TokenStorage>(storage);
    expect(authMiddleware.redirect(AppRoutes.checkout)?.name, AppRoutes.login);

    await storage.saveTokens(
      accessToken: 'token-123',
      refreshToken: 'refresh-123',
      userRole: 'user',
    );
    expect(authMiddleware.redirect(AppRoutes.checkout), isNull);
    expect(
      roleMiddleware.redirect(AppRoutes.adminShell)?.name,
      AppRoutes.userShell,
    );

    await storage.saveUserRole('admin');
    expect(roleMiddleware.redirect(AppRoutes.adminShell), isNull);
  });
}
