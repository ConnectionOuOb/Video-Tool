import '../config.dart';
import '../object.dart';
import '../security/paths.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

Future<List<Video>> videoLoad() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final List<String> jsonList = prefs.getStringList(localKey) ?? [];
  final videos = <Video>[];
  for (final json in jsonList) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is Map<String, dynamic>) {
        final video = Video.fromJson(decoded);
        if (video.path.isNotEmpty && isSafeExistingFile(video.path)) {
          videos.add(video);
        }
      }
    } catch (_) {
      // Skip corrupt entries instead of failing the whole list.
    }
  }
  return videos;
}

Future<void> videoSave(List<Video> videos) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final List<String> jsonList = videos
      .where((v) => v.path.isNotEmpty && isSafeExistingFile(v.path))
      .map((v) => jsonEncode(v.toJson()))
      .toList();
  await prefs.setStringList(localKey, jsonList);
}
