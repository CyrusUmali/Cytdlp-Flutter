import 'video_info.dart';

/// What the user picked: video or audio, and the quality cap.
class DownloadChoice {
  final VideoInfo info;
  final bool audio;
  final int? height;
  final int? abr;

  const DownloadChoice(this.info, this.audio, this.height, this.abr);
}
