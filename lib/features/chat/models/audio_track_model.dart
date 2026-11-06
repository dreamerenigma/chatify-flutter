class AudioTrackModel {
  final int id;
  final int size;
  final String path;
  final String title;
  final String? artist;
  final Duration duration;

  const AudioTrackModel({
    required this.id,
    required this.size,
    required this.path,
    required this.title,
    required this.duration,
    this.artist,
  });
}
