import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Plays a bundled video (splash / onboarding). Shows [fallback] until ready.
class VideoBox extends StatefulWidget {
  final String asset;
  final bool loop;
  final VoidCallback? onEnd;
  final Widget fallback;
  final BoxFit fit;
  const VideoBox({super.key, required this.asset, this.loop = true, this.onEnd, this.fallback = const SizedBox(), this.fit = BoxFit.cover});
  @override
  State<VideoBox> createState() => _VideoBoxState();
}

class _VideoBoxState extends State<VideoBox> {
  late final VideoPlayerController ctl = VideoPlayerController.asset(widget.asset, videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
  bool ready = false;
  bool ended = false;

  @override
  void initState() {
    super.initState();
    ctl.setLooping(widget.loop);
    ctl.setVolume(0);
    ctl.addListener(_tick);
    ctl.initialize().then((_) {
      if (!mounted) return;
      setState(() => ready = true);
      ctl.play();
    }).catchError((_) {
      if (mounted && widget.onEnd != null) widget.onEnd!();
    });
  }

  void _tick() {
    final v = ctl.value;
    if (!widget.loop && !ended && v.isInitialized && v.duration > Duration.zero && v.position >= v.duration - const Duration(milliseconds: 120)) {
      ended = true;
      if (widget.onEnd != null) widget.onEnd!();
    }
  }

  @override
  void dispose() {
    ctl.removeListener(_tick);
    ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: !ready
          ? KeyedSubtree(key: const ValueKey('f'), child: widget.fallback)
          : SizedBox.expand(
              key: const ValueKey('v'),
              child: FittedBox(
                fit: widget.fit,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(width: ctl.value.size.width, height: ctl.value.size.height, child: VideoPlayer(ctl)),
              ),
            ),
    );
  }
}
