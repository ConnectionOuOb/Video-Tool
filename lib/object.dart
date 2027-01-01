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
    var safeStart = start.isNegative ? Duration.zero : start;
    if (mediaDuration != null && mediaDuration > Duration.zero && safeStart > mediaDuration) {
      safeStart = mediaDuration;
    }
    var end = safeStart + const Duration(seconds: 15);
    if (mediaDuration != null && mediaDuration > Duration.zero && end > mediaDuration) {
      end = mediaDuration;
    }
    if (end <= safeStart && mediaDuration != null && mediaDuration > Duration.zero) {
      safeStart = mediaDuration > const Duration(seconds: 1)
          ? mediaDuration - const Duration(seconds: 1)
          : Duration.zero;
      end = mediaDuration;
    }
    return VideoSection(start: safeStart, end: end);
  }

  Duration get duration => end - start;

  bool get isValid => end > start && !start.isNegative && !end.isNegative;
}
