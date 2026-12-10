class Release{
  final String downloadUrl;
  final String version;

  Release({
    required this.downloadUrl,
    required this.version
  });
}

class Result<T>{
  final T? body;
  final bool success;

  Result({
    required this.success,
    this.body
  });
}