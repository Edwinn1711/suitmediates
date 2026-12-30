/// Build-time configuration, supplied with `--dart-define-from-file=env.json`.
abstract final class AppConfig {
  static const String baseUrl = 'https://reqres.in';

  static const String _rawApiKey = String.fromEnvironment('REQRES_API_KEY');
  static const String _placeholderApiKey = 'YOUR_API_KEY';

  /// The Reqres key, or an empty string when none has been configured.
  static const String apiKey = _rawApiKey == _placeholderApiKey
      ? ''
      : _rawApiKey;
}
