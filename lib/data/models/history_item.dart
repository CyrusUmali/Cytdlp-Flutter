class HistoryItem {
  final String id;
  final String title;
  final String? channel;
  final String? thumbnail;
  final int? duration;
  final String uri; // content:// URI in Downloads/Cytdlp
  final String name;
  final int size;
  final bool isAudio;

  const HistoryItem({
    required this.id,
    required this.title,
    this.channel,
    this.thumbnail,
    this.duration,
    required this.uri,
    required this.name,
    required this.size,
    required this.isAudio,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'channel': channel,
        'thumbnail': thumbnail,
        'duration': duration,
        'uri': uri,
        'name': name,
        'size': size,
        'isAudio': isAudio,
      };

  factory HistoryItem.fromJson(Map<String, dynamic> j) => HistoryItem(
        id: j['id'] as String,
        title: j['title'] as String,
        channel: j['channel'] as String?,
        thumbnail: j['thumbnail'] as String?,
        duration: (j['duration'] as num?)?.toInt(),
        uri: j['uri'] as String,
        name: j['name'] as String,
        size: (j['size'] as num).toInt(),
        isAudio: j['isAudio'] as bool,
      );
}
