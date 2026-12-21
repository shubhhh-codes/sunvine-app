import '../../../core/network/sunvine_api_client.dart';

class BuzzPostModel {
  const BuzzPostModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.tag,
    required this.isComingSoon,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String summary;
  final String tag;
  final bool isComingSoon;
  final DateTime? createdAt;

  String get timeAgoLabel {
    final dt = createdAt;
    if (dt == null) return 'Recent';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes.clamp(1, 59)}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  factory BuzzPostModel.fromJson(Map<String, dynamic> json) {
    return BuzzPostModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      tag: json['tag']?.toString() ?? '#Sunvine',
      isComingSoon:
          (json['isComingSoon'] as bool?) ??
          (json['is_coming_soon'] as bool?) ??
          false,
      createdAt: DateTime.tryParse(
        json['createdAt']?.toString() ?? json['created_at']?.toString() ?? '',
      ),
    );
  }
}

class BuzzRepository {
  BuzzRepository({SunvineApiClient? client})
    : _client = client ?? SunvineApiClient();

  final SunvineApiClient _client;

  Future<List<BuzzPostModel>> getPosts() async {
    final json = await _client.getJson('/v1/buzz');
    final raw = (json['posts'] as List<dynamic>? ?? const []);
    return raw
        .map((item) => BuzzPostModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
