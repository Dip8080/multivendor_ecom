import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/storage/token_storage.dart';
import '../app_routes.dart';

/// Restricts admin routes to authenticated accounts with `role == "admin"`.
class RoleMiddleware extends GetMiddleware {
  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<TokenStorage>()) {
      return const RouteSettings(name: AppRoutes.login);
    }
    final role = Get.find<TokenStorage>().cachedUserRole;
    if (role != 'admin') {
      return const RouteSettings(name: AppRoutes.userShell);
    }
    return null;
  }
}
