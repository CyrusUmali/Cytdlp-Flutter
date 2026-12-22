import '../../core/utils/formatters.dart';

class VideoInfo {
  final String url;
  final String title;
  final String? channel;
  final String? thumbnail;
  final int? duration; // seconds
  final List<int> heights; // descending
  final List<int> abrs; // descending

  const VideoInfo({
    required this.url,
    required this.title,
    this.channel,
    this.thumbnail,
    this.duration,
    required this.heights,
    required this.abrs,
  });

  String? get durationText {
    final d = duration;
    if (d == null || d <= 0) return null;
    return formatDuration(d);
  }
}
