/// youtube.com/watch?v=…, youtu.be/…, shorts, live, embed, music.youtube.com
final _ytRe = RegExp(
  r'https?://(?:www\.|m\.|music\.)?(?:youtube\.com/(?:watch\?[^\s]*v=|shorts/|live/|embed/)|youtu\.be/)[\w-]{6,}[^\s]*',
  caseSensitive: false,
);

/// Returns the first YouTube link found in [text], or null.
String? extractYoutubeUrl(String text) => _ytRe.firstMatch(text)?.group(0);
