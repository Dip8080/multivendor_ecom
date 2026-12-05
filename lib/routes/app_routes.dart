/// Centralized GetX named route constants for Bazaarly.
class AppRoutes {
  AppRoutes._();

  // Bootstrap & Auth
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String checkInbox = '/check-inbox';

  // User App Shell & Feature Sub-routes
  static const String userShell = '/user-shell';
  static const String shopSearch = '/shop/search';
  static const String shopSort = '/shop/sort';
  static const String productDetail = '/shop/product';

  // Checkout & Orders
  static const String checkout = '/checkout';
  static const String paymentOutcome = '/payment-outcome';
  static const String orderDetail = '/orders/detail';

  // Sell
  static const String myListings = '/sell/listings';
  static const String createListing = '/sell/create';
  static const String editListing = '/sell/edit';
  static const String deleteProductConfirm = '/sell/delete-confirm';

  // Profile
  static const String editName = '/profile/edit-name';
  static const String changePassword = '/profile/change-password';

  // Admin Shell & Sub-routes
  static const String adminShell = '/admin-shell';
  static const String adminUserDetail = '/admin/user-detail';
  static const String adminChangeRole = '/admin/change-role';
  static const String adminConfirmRole = '/admin/confirm-role';
  static const String adminDeleteConfirm = '/admin/delete-confirm';
}
