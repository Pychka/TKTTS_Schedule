class Asset {
  final String contentType;
  final String browserDownloadUrl;

  Asset({required this.contentType, required this.browserDownloadUrl});

  factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        contentType: json['content_type'] as String? ?? '',
        browserDownloadUrl: json['browser_download_url'] as String? ?? '',
      );
}