import 'editor.dart';
import '../style.dart';
import '../config.dart';
import '../object.dart';
import '../io/copy.dart';
import '../io/exist.dart';
import '../io/local.dart';
import '../io/picker.dart';
import '../frame/footer.dart';
import '../frame/navigator.dart';
import '../ui/pop/alert.dart';
import '../ui/pop/confirm.dart';
import '../ui/button/icon.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:path/path.dart' as path;

class PageHome extends StatefulWidget {
  const PageHome({super.key});

  @override
  State<PageHome> createState() => _PageHomeState();
}

class _PageHomeState extends State<PageHome> {
  List<Video> videos = [];

  @override
  void initState() {
    super.initState();
    copyPrograms();
    loadVideos();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width > 700;
    return Scaffold(
      appBar: navBar(
        context,
        'project_name'.tr(),
        videoCreate(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: 16,
            horizontal: width * (isWide ? 0.2 : 0.05),
          ),
          child: videos.isEmpty
              ? Center(
                  child: Text(
                    'home_video_recent_no'.tr(),
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                )
              : videoList(),
        ),
      ),
      bottomNavigationBar: footer(),
    );
  }

  Widget videoCreate() {
    return iconButtonActionOutline(
      Icons.add,
      'home_video_new'.tr(),
      () {
        selectSingleFilePath(supportedExtensions).then((value) {
          if (!mounted) return;
          if (value.isEmpty) {
            showInfo(context, 'home_video_not_select'.tr(), isAlert: true);
            return;
          }

          if (videos.any((element) => element.path == value)) {
            showInfo(context, 'home_video_exist'.tr(), isAlert: true);
            return;
          }

          videos.add(
            Video(
              name: path.basename(value),
              path: value,
            ),
          );

          videoSave(videos);
          setState(() {});
        });
      },
    );
  }

  Widget videoList() {
    return ListView.builder(
      itemCount: videos.length,
      itemBuilder: (context, index) {
        return videoItem(videos[index]);
      },
    );
  }

  Widget videoItem(Video p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(p.name, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(p.path, style: Theme.of(context).textTheme.bodyMedium),
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: radius15,
          side: BorderSide(color: Theme.of(context).colorScheme.outline),
        ),
        trailing: IconButton(
          tooltip: 'home_video_delete'.tr(),
          icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
          onPressed: () {
            showConfirm(
              context,
              'home_video_delete_confirm'.tr(),
              () {
                deleteVideo(p);
              },
              isAlert: true,
            );
          },
        ),
        onTap: () {
          if (!existFile(p.path)) {
            showInfo(context, 'home_video_not_exist'.tr(), isAlert: true);
            deleteVideo(p);
            return;
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PageEditor(video: p),
            ),
          );
        },
      ),
    );
  }

  Future<void> loadVideos() async {
    videos = await videoLoad();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> deleteVideo(Video p) async {
    videos.remove(p);
    await videoSave(videos);
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> copyPrograms() async {
    if (!Platform.isWindows) {
      return;
    }
    final dirTemp = (await getApplicationCacheDirectory()).path;
    for (final fileName in programWindows) {
      await copyFile(
        '$dirBinWindows/$fileName',
        '$dirTemp/$fileName',
        doChmod: fileName.endsWith('.exe'),
      );
    }
  }
}
