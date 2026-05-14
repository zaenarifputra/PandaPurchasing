class ApiConstants {
  ApiConstants._();

  // Supabase Configuration
  static const String supabaseUrl = 'https://cpprmuwjplayrqezwzlo.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNwcHJtdXdqcGxheXJxZXp3emxvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc2NDUwMDEsImV4cCI6MjA5MzIyMTAwMX0.Ww0cS8NqCVQ-5r0duCT2oPzC5PxyrO2hJL9L9JSH-SM';

  // API Endpoints
  static const String authEndpoint = '/auth/v1';
  static const String restEndpoint = '/rest/v1';

  // Timeout
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
