import 'package:get/get.dart';

import '../core/widgets/foundation_screens.dart';
import '../features/auth/presentation/bindings/auth_binding.dart';
import '../features/auth/presentation/bindings/splash_binding.dart';
import '../features/auth/presentation/screens/check_your_inbox_screen.dart';
import '../features/auth/presentation/screens/create_account_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import 'app_routes.dart';
import 'middlewares/auth_middleware.dart';
import 'middlewares/role_middleware.dart';

/// Centralized GetX route table connecting routes, screens, bindings, and guards.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage<void>(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.register,
      page: () => const CreateAccountScreen(),
      binding: AuthBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: AuthBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.checkInbox,
      page: () => const CheckYourInboxScreen(),
    ),

    // User App
    GetPage<void>(
      name: AppRoutes.userShell,
      page: () => const FoundationRoutePlaceholder(title: 'Shop'),
    ),
    GetPage<void>(
      name: AppRoutes.shopSearch,
      page: () => const FoundationRoutePlaceholder(title: 'Search'),
    ),
    GetPage<void>(
      name: AppRoutes.shopSort,
      page: () => const FoundationRoutePlaceholder(title: 'Sort listings'),
    ),
    GetPage<void>(
      name: AppRoutes.productDetail,
      page: () => const FoundationRoutePlaceholder(title: 'Product detail'),
    ),

    // Protected User Flows
    GetPage<void>(
      name: AppRoutes.checkout,
      page: () => const FoundationRoutePlaceholder(title: 'Checkout'),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.paymentOutcome,
      page: () => const FoundationRoutePlaceholder(title: 'Payment status'),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.orderDetail,
      page: () => const FoundationRoutePlaceholder(title: 'Order details'),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.myListings,
      page: () => const FoundationRoutePlaceholder(title: 'My listings'),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.createListing,
      page: () => const FoundationRoutePlaceholder(title: 'Create a listing'),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.editListing,
      page: () => const FoundationRoutePlaceholder(title: 'Edit product'),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.deleteProductConfirm,
      page: () => const FoundationRoutePlaceholder(title: 'Delete product'),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.editName,
      page: () => const FoundationRoutePlaceholder(title: 'Edit your name'),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.changePassword,
      page: () => const FoundationRoutePlaceholder(title: 'Change password'),
      middlewares: [AuthMiddleware()],
    ),

    // Admin Flows
    GetPage<void>(
      name: AppRoutes.adminShell,
      page: () => const FoundationRoutePlaceholder(title: 'Admin dashboard'),
      middlewares: [AuthMiddleware(), RoleMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.adminUserDetail,
      page: () => const FoundationRoutePlaceholder(title: 'User details'),
      middlewares: [AuthMiddleware(), RoleMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.adminChangeRole,
      page: () => const FoundationRoutePlaceholder(title: 'Change role'),
      middlewares: [AuthMiddleware(), RoleMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.adminConfirmRole,
      page: () => const FoundationRoutePlaceholder(title: 'Confirm role change'),
      middlewares: [AuthMiddleware(), RoleMiddleware()],
    ),
    GetPage<void>(
      name: AppRoutes.adminDeleteConfirm,
      page: () => const FoundationRoutePlaceholder(title: 'Delete account'),
      middlewares: [AuthMiddleware(), RoleMiddleware()],
    ),
  ];
}
