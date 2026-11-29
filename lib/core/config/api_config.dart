class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue:
        'https://lifeline-broker-bf52ef8b.canadacentral.cloudapp.azure.com',
  );
}
