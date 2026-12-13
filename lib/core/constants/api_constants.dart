/// API version
class ApiConstants {
  ApiConstants._();

  /// API version
  static const String apiVersion = 'v1';

  /// Base URLs for different environments
  static const String devBaseUrl = 'https://dev-admin.takshallinone.in/api';
  // Staging API. Set the real stage URL at build time with
  // --dart-define=STAGING_API_BASE_URL=https://...  (optional). Defaults to the
  // dev/stage server, so the stage branch needs no extra CI setup.
  static const String stagingBaseUrl = String.fromEnvironment(
    'STAGING_API_BASE_URL',
    defaultValue: 'https://dev-admin.takshallinone.in/api',
  );

  /// Base URL of the running build (set once at startup from AppConfig).
  /// Defaults to production so nothing changes if it is never set.
  static String activeBaseUrl = prodBaseUrl;
  static const String prodBaseUrl = 'https://taksh-admin.takshallinone.in/api';

  /// Timeout configurations
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  /// Authentication endpoints
  static const String login = '/auth/login';
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh-token';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  /// Dashboard endpoint
  static const String dashboard = '/dashboard';
  static const String ecommerceBanners = '/ecommerce/banners';
  static const String expressDashboard = '/express-30/dashboard';

  /// Common Quick + Standard screens (home_mode = common)
  static const String homeConfig = '/app/home-config';

  /// Colour theme the admin picked for the customer app (Settings > App Theme).
  static const String appTheme = '/app/theme';
  static const String commonDashboard = '/common/dashboard';
  static const String commonCategories = '/common/categories';
  static const String commonProducts = '/common/products';
  static const String commonSearch = '/common/search';
  /// POST, multipart `image`: products that look like the photo.
  static const String commonImageSearch = '/common/image-search';
  static String commonResolveProduct(int id) => '/common/products/$id/resolve';

  /// User endpoints
  static const String currentUser = '/user/me';
  static const String profile = '/auth/profile';
  static const String updateProfile = '/auth/update-profile';
  static const String changePassword = '/user/change-password';
  static const String deleteAccount = '/auth/delete-account';

  /// Restaurant endpoints
  static const String restaurants = '/restaurants';
  static const String restaurantCategories = '/restaurants/categories';
  static const String popularRestaurants = '/restaurants/popular';
  static const String nearbyRestaurants = '/restaurants/nearby';

  /// Menu endpoints
  static String restaurantMenu(String restaurantId) =>
      '/restaurants/$restaurantId/menu';

  static String menuItem(String itemId) => '/menu/$itemId';
  static const String searchMenu = '/menu/search';

  /// Cart endpoints
  static const String cart = '/cart/cart';
  static const String cartQuote = '/cart/quote';
  static const String addToCart = '/cart/add';
  static const String updateCartItem = '/cart/update';

  static String removeCartItem(String itemId) => '/cart/item/$itemId';
  static const String clearCart = '/cart/clear';
  static const String applyCoupon = '/cart/coupon/apply';
  static const String removeCoupon = '/cart/coupon/remove';

  /// Order endpoints
  static const String orders = '/order/orders';
  static const String placeOrder = '/order/place';

  static String orderDetails(int orderId) => '/order/orders/$orderId';
  static String quickDeliveryLocation(int orderId) =>
      '/order/orders/$orderId/delivery-location';
  static String cancelOrder(int orderId) => '/order/orders/$orderId/cancel';
  static const String returnRequest = '/return/customer/create';
  static const String returnUploadMedia = '/return/customer/upload-media';
  static const String orderHistory = '/orders/history';

  static String trackOrder(String orderId) => '/orders/$orderId/track';

  /// Server origin without the `/api` suffix.
  /// Invoice endpoints live outside the API prefix.
  static String serverOriginFromBaseUrl(String baseUrl) {
    final trimmed = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    if (trimmed.endsWith('/api')) {
      return trimmed.substring(0, trimmed.length - 4);
    }
    return trimmed;
  }

  /// Public page of a product, for sharing (WhatsApp etc.): `<server>/p/<id>`.
  /// Opens in any browser with the picture, name, price and "Get the app"
  /// (served by the admin server, ProductSharePageController).
  static String productShareUrl(int productId, {String? baseUrl}) =>
      '${serverOriginFromBaseUrl(baseUrl ?? activeBaseUrl)}/p/$productId';

  /// Public page of a shop, for sharing: `<server>/s/<id>`. Opens in any
  /// browser with the shop's picture, name, rating, a few products and
  /// "Get the app" (served by the admin server, ShopSharePageController).
  static String shopShareUrl(int shopId, {String? baseUrl}) =>
      '${serverOriginFromBaseUrl(baseUrl ?? activeBaseUrl)}/s/$shopId';

  /// Absolute URL for the invoice PDF download.
  ///
  /// Uses the API route (`/api/orders/{order_number}/invoice`), which streams
  /// the PDF and, when a Bearer token is sent, is scoped to the user's own
  /// orders. The web route `/orders/{n}/invoice/file` is behind the admin
  /// session `auth` middleware and redirects customers to an HTML login page.
  static String orderInvoiceFile(
    String orderNumber, {
    required String baseUrl,
  }) {
    final trimmed = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final apiBase = trimmed.endsWith('/api') ? trimmed : '$trimmed/api';
    return '$apiBase/orders/${Uri.encodeComponent(orderNumber)}/invoice';
  }

  /// Address endpoints
  static const String addresses = '/address/addresses';
  static const String addAddress = '/address/add';

  static String updateAddress(String addressId) => '/address/$addressId';

  static String deleteAddress(String addressId) =>
      '/address/user/addresses/delete';

  // The id is sent in the request body (address_id), not in the path.
  static String setDefaultAddress(String addressId) =>
      '/address/user/addresses/set-default';

  /// Payment endpoints
  static const String paymentMethods = '/payments/methods';

  /// Which of cash on delivery / online the admin has left on, per kind of order.
  static const String paymentOptions = '/payment-options';
  static const String createPayment =
      '/payments/create'; // Creates Razorpay order
  static const String verifyPayment =
      '/payments/verify'; // Verifies payment signature
  static const String paymentHistory = '/payments/history';

  static String paymentStatus(String orderId) => '/payments/status/$orderId';

  /// Favorites endpoints
  static const String favorites = '/favorites';
  static const String addToFavorites = '/favorites/add';

  static String removeFromFavorites(String restaurantId) =>
      '/favorites/remove/$restaurantId';

  /// Notifications endpoints
  static const String notifications = '/notifications';

  static String markAsRead(String notificationId) =>
      '/notifications/$notificationId/read';
  static const String markAllAsRead = '/notifications/read-all';

  /// Register / remove this device for push notifications (FCM token).
  static const String deviceToken = '/notifications/device-token';

  /// Location endpoints
  static const String searchLocation = '/location/search';
  static const String geocode = '/location/geocode';
  static const String reverseGeocode = '/location/reverse-geocode';

  /// Category endpoints
  static const String categories = '/ecommerce/categories';

  /// Product endpoints
  static const String products = '/products';
  static const String productSearch = '/products/search';

  static const String recentSearches = '/product/recent-searches';
  static const String recentViews = '/product/recent-views';

  static String productDetails(int productId) => '/products/$productId';
  static const String expressProducts = '/express-30/products';
  static String quickProductAvailability(int productId) =>
      '/express-30/products/$productId/availability';
  static const String ecommerceProducts = '/ecommerce/products';
  static const String ecommerceShops = '/ecommerce/shops';
  static String ecommerceShop(int shopId) => '/ecommerce/shops/$shopId';

  static String ecommerceProductDetails(int productId) =>
      '/ecommerce/products/$productId';

  static String ecommerceCheckDelivery(int productId) =>
      '/ecommerce/products/$productId/check-delivery';

  /// Delivery boy endpoints
  static const String deliveryBoyJoinRequest = '/delivery-boy/join-request';

  /// Vendor endpoints
  static const String vendorRegister = '/vendor/register';

  /// Vendor join lead (customer app). The Taksh team calls back and
  /// registers the vendor on the panel.
  static const String vendorJoinRequest = '/vendor/join-request';

  /// Rate & review the Taksh app (one per user)
  static const String appReview = '/app-review';

  /// The customer's coupons for Profile > My Coupons (active first).
  static const String myCoupons = '/coupons/mine';

  /// Refer & Earn: my code and referrals / apply a friend's code / is it on (no login).
  static const String referral = '/referral';
  static const String referralApply = '/referral/apply';
  static const String referralStatus = '/referral/status';

  /// Offer popups set by admin (Offers & Popups). Works without login too.
  static const String offerPopups = '/offers/popups';

  /// Meta (Facebook) SDK settings from admin (public).
  static const String metaConfig = '/meta/config';

  /// Address search (Google Places behind Laravel; the Google key never reaches the app).
  static const String placesAutocomplete = '/places/autocomplete';
  static const String placesDetails = '/places/details';

  /// Development endpoints
  static const String developmentRequest = '/development-request';

  /// Callback endpoints
  static const String requestCallback = '/request-callback';

  /// Bank detail endpoints
  static const String saveBankDetail = '/bank-detail';
  static const String bankDetails = '/bank-detail';

  /// Wallet endpoints
  static const String wallet = '/wallet';

  /// Home Service endpoints
  static const String services = '/service/services';
  static const String serviceInquiry = '/service/service-inquiry';
  static const String serviceOrders = '/service/service-orders';
  static const String courierDeliveryPartners =
      '/service/courier/delivery-partners';
  static const String courierQuote = '/service/courier/quote';
  static const String courierBookings = '/service/courier/bookings';
  static const String courierPaymentCreate = '/service/courier/payment/create';
  static const String courierPaymentVerify = '/service/courier/payment/verify';

  static String courierBookingDetail(int id) => '/service/courier/bookings/$id';

  static String courierBookingCancel(int id) =>
      '/service/courier/bookings/$id/cancel';

  /// Invoice PDF of a paid courier booking (own bookings only).
  static String courierBookingInvoice(int id) =>
      '/service/courier/bookings/$id/invoice';

  /// Invoice PDF of a paid marketplace service booking (own bookings only).
  static String serviceBookInvoice(int id) => '/service/book/$id/invoice';
  static const String electricianBookings = '/service/electrician/bookings';
  static const String plumberBookings = '/service/plumber/bookings';
  static const String salonBookings = '/service/salon/bookings';

  /// Marketplace service booking (availability + booking + payment order).
  static const String serviceBook = '/service/book';

  /// Verifies a marketplace service booking payment signature.
  static const String serviceBookVerify = '/service/book/verify';

  static String serviceBookDetail(int bookingId) => '/service/book/$bookingId';

  static String serviceBookCancel(int bookingId) =>
      '/service/book/$bookingId/cancel';
}
