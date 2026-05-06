class ApiConstants {
  ApiConstants._();

  // Supabase Configuration
  // TODO: Ganti dengan URL dan Key Supabase Anda
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  // API Endpoints
  static const String authEndpoint = '/auth/v1';
  static const String restEndpoint = '/rest/v1';

  // Timeout
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
