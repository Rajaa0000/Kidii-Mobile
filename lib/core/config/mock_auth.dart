/// Temporary
const bool kMockAuth = bool.fromEnvironment('MOCK_AUTH', defaultValue: true);

/// The dummy "email" confirmation code accepted while [kMockAuth] is on.
const String kMockCode = '123456';
