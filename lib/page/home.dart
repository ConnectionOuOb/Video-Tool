import 'editor.dart';
import '../style.dart';
import '../config.dart';
import '../object.dart';
import '../io/copy.dart';
import '../io/exist.dart';
import '../io/local.dart';
import '../io/picker.dart';
import '../security/paths.dart';
import '../frame/footer.dart';
import '../frame/navigator.dart';
import '../ui/pop/alert.dart';
import '../ui/pop/confirm.dart';
import '../ui/button/icon.dart';
import '../ui/button/text.dart';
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
  bool loading = true;

  @override
  void initState() {
    super.initState();
    copyPrograms();
    loadVideos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: navBar(
        context,
        'project_name'.tr(),
        videoCreate(),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;
            final horizontal = isWide ? 48.0 : 16.0;
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16, horizontal: horizontal),
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : videos.isEmpty
                          ? _emptyState()
                          : videoList(),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: footer(),
    );
  }

  Widget _emptyState() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.video_library_outlined, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'home_video_recent_no'.tr(),
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            textIconButtonAction(
              Icons.add,
              'home_video_new'.tr(),
              _addVideo,
            ),
          ],
        ),
      ),
    );
  }

  Widget videoCreate() {
    return iconButtonActionOutline(
      Icons.add,
      'home_video_new'.tr(),
      _addVideo,
    );
  }

  Future<void> _addVideo() async {
    final value = await selectSingleFilePath(supportedExtensions);
    if (!mounted) return;
    if (value.isEmpty) {
      showInfo(context, 'home_video_not_select'.tr(), isAlert: true);
      return;
    }
    if (!isSafeExistingFile(value) || !existFile(value)) {
      showInfo(context, 'home_video_invalid_path'.tr(), isAlert: true);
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

    await videoSave(videos);
    if (mounted) setState(() {});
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
        subtitle: Text(
          p.path,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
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
            showConfirm(
              context,
              'home_video_not_exist'.tr(),
              () {
                deleteVideo(p);
              },
              isAlert: true,
            );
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
      setState(() => loading = false);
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
