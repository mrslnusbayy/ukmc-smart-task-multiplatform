class AppConfig {
  const AppConfig({
    this.apiBaseUrl = const String.fromEnvironment('API_BASE_URL'),
    this.demo = const bool.fromEnvironment('DEMO_MODE'),
  });
  final String apiBaseUrl;
  final bool demo;
  Uri? get tasksUri {
    final base = Uri.tryParse(apiBaseUrl);
    if (base == null ||
        base.scheme != 'https' ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment ||
        base.port < 1 ||
        base.port > 65535 ||
        RegExp(r'[\s\\@]').hasMatch(apiBaseUrl)) {
      return null;
    }
    return base.replace(
      path: '${base.path.replaceFirst(RegExp(r'/+$'), '')}/tasks.php',
    );
  }
}
