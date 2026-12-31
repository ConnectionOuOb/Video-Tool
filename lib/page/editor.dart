import '../style.dart';
import '../object.dart';
import '../io/clip.dart';
import '../io/picker.dart';
import '../frame/footer.dart';
import '../ui/pop/alert.dart';
import '../ui/button/text.dart';
import '../ui/button/icon.dart';
import '../security/paths.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class PageEditor extends StatefulWidget {
  const PageEditor({super.key, required this.video});

  final Video video;

  @override
  State<PageEditor> createState() => _PageEditorState();
}

class _PageEditorState extends State<PageEditor> {
  int editing = -1;
  bool onEditingStart = true;
  String? loadError;
  List<VideoSection> sections = [];
  final GlobalKey _keyPlayer = GlobalKey();
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.video.path));
    _controller.initialize().then((_) {
      if (mounted) setState(() {});
    }).catchError((error) {
      if (mounted) {
        setState(() => loadError = error.toString());
      }
    });
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Duration _clampSeek(Duration target) {
    final duration = _controller.value.duration;
    if (target < Duration.zero) return Duration.zero;
    if (duration > Duration.zero && target > duration) return duration;
    return target;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width > 700;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.video.name),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 10,
              horizontal: width * (isWide ? 0.2 : 0.05),
            ),
            child: Column(
              children: [
                videoPlayer(),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 12),
                videoTool(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: footer(),
    );
  }

  Widget videoPlayer() {
    if (loadError != null) {
      return Text(
        'editor_load_error'.tr(),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    }

    return InkWell(
      borderRadius: radius15,
      onTap: () {
        if (!_controller.value.isInitialized) return;
        if (_controller.value.isPlaying) {
          _controller.pause();
        } else {
          _controller.play();
        }
      },
      child: Container(
        key: _keyPlayer,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: radius15,
          color: Colors.black,
        ),
        child: Column(
          children: [
            _controller.value.isInitialized
                ? AspectRatio(
                    aspectRatio: _controller.value.aspectRatio == 0
                        ? 16 / 9
                        : _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  )
                : const Padding(
                    padding: EdgeInsets.all(48),
                    child: CircularProgressIndicator(),
                  ),
            if (_controller.value.isInitialized)
              Container(
                color: Colors.black.withValues(alpha: 0.7),
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  children: [
                    GestureDetector(
                      onTapDown: (details) => _seekFromLocal(details.localPosition.dx),
                      onHorizontalDragUpdate: (details) {
                        final box = _keyPlayer.currentContext?.findRenderObject() as RenderBox?;
                        if (box == null) return;
                        _seekFromLocal(box.globalToLocal(details.globalPosition).dx);
                      },
                      child: SizedBox(
                        height: 24,
                        child: VideoProgressIndicator(
                          _controller,
                          allowScrubbing: true,
                          colors: VideoProgressColors(
                            playedColor: Theme.of(context).colorScheme.primary,
                            bufferedColor: Colors.grey.shade400,
                            backgroundColor: Colors.grey.shade300,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    videoControl(),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _seekFromLocal(double dx) {
    final playerBox = _keyPlayer.currentContext?.findRenderObject() as RenderBox?;
    if (playerBox == null || playerBox.size.width <= 0) return;
    final percentage = (dx / playerBox.size.width).clamp(0.0, 1.0);
    final targetTime = _controller.value.duration * percentage;
    if (editing >= 0 && editing < sections.length) {
      if (onEditingStart) {
        sections[editing].start = targetTime;
      } else {
        sections[editing].end = targetTime;
      }
    }
    _controller.seekTo(targetTime);
  }

  Widget videoControl() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        iconButtonAction(
          Icons.replay_30_outlined,
          '${'editor_backward'.tr()} 30 ${'editor_second'.tr()}',
          () => _controller.seekTo(_clampSeek(_controller.value.position - const Duration(seconds: 30))),
          color: Colors.white,
        ),
        iconButtonAction(
          Icons.replay_5_outlined,
          '${'editor_backward'.tr()} 5 ${'editor_second'.tr()}',
          () => _controller.seekTo(_clampSeek(_controller.value.position - const Duration(seconds: 5))),
          color: Colors.white,
        ),
        iconButtonAction(
          Icons.replay_outlined,
          'editor_replay'.tr(),
          () {
            _controller.pause();
            _controller.seekTo(Duration.zero);
          },
          color: Colors.white,
        ),
        iconButtonAction(
          _controller.value.isPlaying ? Icons.pause_outlined : Icons.play_arrow_outlined,
          _controller.value.isPlaying ? 'editor_pause'.tr() : 'editor_play'.tr(),
          () {
            if (_controller.value.isPlaying) {
              _controller.pause();
            } else {
              _controller.play();
            }
          },
          color: Colors.white,
        ),
        iconButtonAction(
          Icons.forward_5_outlined,
          '${'editor_forward'.tr()} 5 ${'editor_second'.tr()}',
          () => _controller.seekTo(_clampSeek(_controller.value.position + const Duration(seconds: 5))),
          color: Colors.white,
        ),
        iconButtonAction(
          Icons.forward_30_outlined,
          '${'editor_forward'.tr()} 30 ${'editor_second'.tr()}',
          () => _controller.seekTo(_clampSeek(_controller.value.position + const Duration(seconds: 30))),
          color: Colors.white,
        ),
      ],
    );
  }

  Widget videoTool() {
    return Column(
      children: [
        textIconButtonAction(
          Icons.add,
          'editor_section_add'.tr(),
          () {
            if (!_controller.value.isInitialized) return;
            sections.add(
              VideoSection.init(
                _controller.value.position,
                mediaDuration: _controller.value.duration,
              ),
            );
            setState(() {});
          },
        ),
        const SizedBox(height: 12),
        if (sections.isNotEmpty)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: sections.asMap().entries.map((e) => videoSection(e.key, e.value)).toList(),
          ),
      ],
    );
  }

  Widget videoSection(int index, VideoSection vs) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 180),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius15,
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            textButtonAction(
              formatFfmpegTime(vs.start),
              () {
                if (editing == index && onEditingStart) {
                  editing = -1;
                } else {
                  editing = index;
                  onEditingStart = true;
                }
                _controller.seekTo(vs.start);
                setState(() {});
              },
              selected: index == editing && onEditingStart,
            ),
            Icon(Icons.arrow_drop_down, color: Theme.of(context).colorScheme.onSurface),
            textButtonAction(
              formatFfmpegTime(vs.end),
              () {
                if (editing == index && !onEditingStart) {
                  editing = -1;
                } else {
                  editing = index;
                  onEditingStart = false;
                }
                _controller.seekTo(vs.end);
                setState(() {});
              },
              selected: index == editing && !onEditingStart,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                iconButtonActionOutline(
                  Icons.save_alt,
                  'editor_section_download'.tr(),
                  () => _exportSection(vs),
                ),
                const SizedBox(width: 8),
                iconButtonActionOutline(
                  Icons.delete_outline,
                  'editor_section_delete'.tr(),
                  () {
                    sections.remove(vs);
                    if (editing >= sections.length) editing = -1;
                    setState(() {});
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportSection(VideoSection vs) async {
    if (vs.start >= vs.end) {
      showInfo(context, 'editor_section_error'.tr(), isAlert: true);
      return;
    }
    final folder = await selectFolder();
    if (!mounted) return;
    if (folder.isEmpty) {
      showInfo(context, 'editor_section_not_select'.tr(), isAlert: true);
      return;
    }
    EasyLoading.show(status: 'loading'.tr());
    try {
      final result = await clipVideo(widget.video.path, folder, vs.start, vs.end);
      if (!mounted) return;
      if (result.isEmpty) {
        showInfo(context, 'editor_section_download_success'.tr());
      } else if (result == 'missing_ffmpeg') {
        showInfo(context, 'missing_ffmpeg'.tr(), isAlert: true);
      } else {
        showInfo(context, 'editor_section_download_error'.tr(), isAlert: true);
      }
    } finally {
      EasyLoading.dismiss();
    }
  }
}
