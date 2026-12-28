/// API Constants
class ApiConstants {
  // Base URL - Update this with your actual API URL
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:5000/api',
  );

  // Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String googleAuthEndpoint = '/auth/google';
  static const String selectTenantEndpoint = '/auth/select-tenant';

  // Inventory
  static const String productsEndpoint = '/inventory/products';
  static const String uomEndpoint = '/inventory/uom';

  // Contacts
  static const String contactsEndpoint = '/contacts';

  // Accounts
  static const String accountsEndpoint = '/accounts';

  // Employees
  static const String employeesEndpoint = '/employees';

  // Transactions
  static const String purchasesEndpoint = '/transactions/purchases';
  static const String salesEndpoint = '/transactions/sales';
  static const String salesOrdersEndpoint = '/transactions/sales-orders';
  static const String paymentsEndpoint = '/transactions/payments';
  static const String receiptsEndpoint = '/transactions/receipts';

  // Reports
  static const String tailorWorkOrderReport = '/reports/tailor-work-orders';
  static const String deliveryDueReport = '/reports/delivery-due';
  static const String customerAmountDueReport = '/reports/customer-amount-due';
  static const String tailorAmountDueReport = '/reports/tailor-amount-due';
  static const String finishedItemSalesReport = '/reports/finished-item-sales';
  static const String rawMaterialIssuedReport = '/reports/raw-material-issued';
  static const String stockReport = '/reports/stock';
  static const String ledgerStatementReport = '/reports/ledger-statement';
  static const String cashBookReport = '/reports/cash-book';
  static const String bankBookReport = '/reports/bank-book';
  static const String dayBookReport = '/reports/day-book';
  static const String billWiseOutstandingReport =
      '/reports/bill-wise-outstanding';
}

/// App Constants
class AppConstants {
  static const String appName = 'algoTailor';
  static const String defaultLocale = 'en';

  // Shared Preferences Keys
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyTenantId = 'tenant_id';
  static const String keyUserId = 'user_id';
  static const String keyLocale = 'locale';
}

/// Error Messages
class ErrorMessages {
  static const String networkError = 'Please check your internet connection';
  static const String serverError =
      'Something went wrong. Please try again later';
  static const String authError = 'Authentication failed';
  static const String validationError = 'Please check your input';
  static const String cacheError = 'Failed to load cached data';
}
