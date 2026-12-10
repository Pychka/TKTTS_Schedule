import 'package:tktts_schedule/services/auto_update_app/asset.dart';

class GitHubRelease {
  final String tagName;
  final List<Asset> assets;

  GitHubRelease({required this.tagName, required this.assets});

  factory GitHubRelease.fromJson(Map<String, dynamic> json) => GitHubRelease(
        tagName: json['tag_name'] as String? ?? '',
        assets: (json['assets'] as List<dynamic>? ?? const [])
            .map((e) => Asset.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}