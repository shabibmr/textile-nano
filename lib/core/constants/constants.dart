/// API Constants
class ApiConstants {
  // Base URL - Update this with your actual API URL
  static const String baseUrl = 'https://api.algotailor.com/v1';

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
  static const String itemWiseSalesEndpoint = '/reports/item-wise-sales';
  static const String itemWisePurchaseEndpoint = '/reports/item-wise-purchase';
  static const String salesmanWiseEndpoint = '/reports/salesman-wise';
  static const String stockEndpoint = '/reports/stock';
  static const String ledgerEndpoint = '/reports/ledger';
  static const String bankEndpoint = '/reports/bank';
  static const String cashEndpoint = '/reports/cash';
  static const String pendingCustomerCreditEndpoint =
      '/reports/pending-customer-credit';
  static const String pendingVendorPaymentsEndpoint =
      '/reports/pending-vendor-payments';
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
