class Video {
  String name;
  String path;

  Video({
    required this.name,
    required this.path,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      name: (json['name'] ?? '').toString(),
      path: (json['path'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
    };
  }
}

class VideoSection {
  Duration start;
  Duration end;

  VideoSection({
    required this.start,
    required this.end,
  });

  factory VideoSection.init(Duration start, {Duration? mediaDuration}) {
    var end = start + const Duration(seconds: 15);
    if (mediaDuration != null && end > mediaDuration) {
      end = mediaDuration;
    }
    return VideoSection(start: start, end: end);
  }
}
