// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter E-Commerce';

  @override
  String get settings => 'Settings';

  @override
  String get generalSettings => 'General Settings';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get notifications => 'Notifications';

  @override
  String get language => 'Language';

  @override
  String get support => 'Support';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get aboutUs => 'About Us';

  @override
  String get login => 'Login';

  @override
  String get signUp => 'Sign Up';

  @override
  String get dontHaveAccount => 'Don\'t have an account? Sign Up';

  @override
  String get alreadyHaveAccount => 'Already have an account? Login';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get name => 'Name';

  @override
  String get home => 'Home';

  @override
  String get cart => 'Cart';

  @override
  String get profile => 'Profile';

  @override
  String get accountInformation => 'Account Information';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirmation => 'Are you sure you want to logout?';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get orders => 'Orders';

  @override
  String get myOrders => 'My Orders';

  @override
  String get enterName => 'Please enter your name';

  @override
  String get enterEmail => 'Please enter your email';

  @override
  String get enterValidEmail => 'Please enter a valid email';

  @override
  String get enterPassword => 'Please enter your password';

  @override
  String get passwordLength => 'Password must be at least 6 characters';

  @override
  String get updateProfile => 'Update Profile';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get verifyEmail => 'Verify Email';

  @override
  String get verifyCode => 'Verify Code';

  @override
  String get accountVerified => 'Account verified successfully';

  @override
  String get verificationFailed => 'Verification failed';

  @override
  String get changePassword => 'Change Password';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get updatePassword => 'Update Password';

  @override
  String get guest => 'Guest';

  @override
  String get notProvided => 'Not provided';

  @override
  String get edit => 'Edit';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get noProductsFound => 'No products found';

  @override
  String get products => 'Products';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get lowStock => 'Low Stock';

  @override
  String get contactSupport => 'Contact Support';

  @override
  String get myWishlist => 'My Wishlist';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get analytics => 'Analytics';

  @override
  String get productManagement => 'Product Management';

  @override
  String get loginFailed => 'Invalid email or password';

  @override
  String get errorPrefix => 'Error: ';

  @override
  String get profilePictureUpload => 'Profile picture upload coming soon!';

  @override
  String get deleteAccountConfirmationBody =>
      'Are you sure you want to delete your account? This action is irreversible and will permanently delete all your personal data and order history.';

  @override
  String get delete => 'Delete';

  @override
  String get accountDeleted => 'Account and data deleted successfully.';

  @override
  String get fillAllFields => 'Please fill in all fields';

  @override
  String get updated => 'updated successfully!';

  @override
  String get success => 'Success';

  @override
  String get filterAndSort => 'Filter & Sort';

  @override
  String get sortBy => 'SORT BY';

  @override
  String get sortDefault => 'Default';

  @override
  String get priceLowHigh => 'Price (Low-High)';

  @override
  String get priceHighLow => 'Price (High-Low)';

  @override
  String get nameAZ => 'Name (A-Z)';

  @override
  String get country => 'Country';

  @override
  String get allCountries => 'All Countries';

  @override
  String get priceRange => 'Price Range';

  @override
  String get reset => 'Reset';

  @override
  String get apply => 'Apply';

  @override
  String get wishlistEmpty => 'Your wishlist is empty';

  @override
  String get startShopping => 'Start Shopping';

  @override
  String get verificationRequired => 'Email Verification Required';

  @override
  String get verificationRequiredBody =>
      'Please verify your email address to access the application. We\'ve sent a code to:';

  @override
  String get codeSent => 'Code sent!';

  @override
  String get resendCode => 'Resend Code';

  @override
  String get verify => 'Verify';

  @override
  String get logoutToSwitch => 'Logout to switch account';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get emailInvalid => 'Please enter a valid email';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String fieldRequired(Object field) {
    return '$field is required';
  }

  @override
  String get statusPending => 'Pending';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusShipped => 'Shipped';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get sendCode => 'Send Code';

  @override
  String get enterResetCode => 'Enter Reset Code';

  @override
  String get enterNewPassword => 'Enter New Password';

  @override
  String get resetCodeSent => 'Reset code sent to your email';

  @override
  String get passwordResetSuccess => 'Password reset successfully';

  @override
  String get overview => 'Overview';

  @override
  String get totalRevenue => 'Total Revenue';

  @override
  String get totalSales => 'Total Sales';

  @override
  String get avgOrderValue => 'Avg. Order Value';

  @override
  String get totalProducts => 'Total Products';

  @override
  String get viewDetailedAnalytics => 'View Detailed Analytics';

  @override
  String get recentOrdersTitle => 'Recent Orders';

  @override
  String get salesByDay => 'Sales by Day';

  @override
  String get salesByCountry => 'Sales by Country';

  @override
  String get topPerformingProducts => 'Top Performing Products';

  @override
  String get noRecentOrders => 'No recent orders';

  @override
  String get unknownProduct => 'Unknown Product';

  @override
  String get salesTrend => 'Sales Trend';

  @override
  String get last7Days => 'Last 7 Days';

  @override
  String get noSalesData => 'No sales data for the last 7 days';

  @override
  String get stock => 'Stock';

  @override
  String get sold => 'Sold';

  @override
  String get manageOrders => 'Manage Orders';

  @override
  String get searchOrders => 'Search Orders';

  @override
  String get orderIdHint => 'Order ID, Name, Product...';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get noOrdersFound => 'No orders found';

  @override
  String get updateStatus => 'Update Status';

  @override
  String get customerDetails => 'Customer Details';

  @override
  String get actions => 'Actions';

  @override
  String get nameZA => 'Name (Z-A)';

  @override
  String get showLowStockOnly => 'Show Low Stock Only';

  @override
  String get noProductsFoundMatching => 'No products found matching';

  @override
  String get deleteConfirmation => 'Are you sure you want to delete';

  @override
  String get addProduct => 'Add Product';

  @override
  String get editProduct => 'Edit Product';

  @override
  String get title => 'Title';

  @override
  String get description => 'Description';

  @override
  String get stockQuantity => 'Stock Quantity';

  @override
  String get save => 'Save';

  @override
  String get create => 'Create';

  @override
  String get salesByCountryTop5 => 'Sales by Country (Top 5 + Others)';

  @override
  String get confirmDelete => 'Confirm Delete';

  @override
  String get address => 'Address';

  @override
  String get price => 'Price';
}
