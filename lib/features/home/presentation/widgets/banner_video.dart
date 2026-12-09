import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Sound settings shared by every video banner of the app.
///
/// - [muted]: the customer's choice (speaker button); kept for the session.
/// - Only one banner is heard at a time: the one that started playing last.
class BannerVideoSound {
  BannerVideoSound._();

  static final ValueNotifier<bool> muted = ValueNotifier<bool>(false);
  static final ValueNotifier<Object?> _audible = ValueNotifier<Object?>(null);
}

/// A video banner: shows the cover picture, then plays the video in place with
/// sound, automatically.
///
/// It plays only while [active] (the slider's current banner), mostly on screen,
/// on a visible tab and with the app in front; otherwise it pauses. When the
/// video ends it calls [onFinished] (the slider moves on) or, with [loop],
/// starts again. Any loading / playing problem keeps the cover picture, so a
/// bad video never breaks the banner.
class BannerVideo extends StatefulWidget {
  final String videoUrl;
  final String coverUrl;
  final bool active;
  final bool loop;
  final VoidCallback? onFinished;

  /// Width / height of the video, once known (lets the slider take its shape).
  final ValueChanged<double>? onAspect;

  const BannerVideo({
    super.key,
    required this.videoUrl,
    required this.coverUrl,
    required this.active,
    this.loop = false,
    this.onFinished,
    this.onAspect,
  });

  @override
  State<BannerVideo> createState() => _BannerVideoState();
}

class _BannerVideoState extends State<BannerVideo> with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;
  bool _visible = false;
  bool _appInFront = true;
  bool _finishedSent = false;
  bool _tickerOn = true;
  late final Key _visibilityKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    BannerVideoSound.muted.addListener(_applyVolume);
    BannerVideoSound._audible.addListener(_applyVolume);
  }

  @override
  void didUpdateWidget(covariant BannerVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _disposeController();
      _ready = false;
      _failed = false;
    }
    _controller?.setLooping(widget.loop);
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // TickerMode turns off when this screen's tab is hidden.
    _tickerOn = TickerMode.of(context);
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appInFront = state == AppLifecycleState.resumed;
    _sync();
  }

  bool get _shouldPlay =>
      widget.active && _visible && _appInFront && _tickerOn && !_failed;

  Future<void> _ensureController() async {
    if (_controller != null || _failed) return;
    final uri = Uri.tryParse(widget.videoUrl);
    if (uri == null) {
      setState(() => _failed = true);
      return;
    }
    final controller = VideoPlayerController.networkUrl(
      uri,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _controller = controller;
    controller.addListener(_onTick);
    try {
      await controller.initialize();
      if (!mounted || _controller != controller) return;
      await controller.setLooping(widget.loop);
      final size = controller.value.size;
      if (size.width > 0 && size.height > 0) {
        widget.onAspect?.call(size.width / size.height);
      }
      setState(() => _ready = true);
      _sync();
    } catch (_) {
      if (mounted && _controller == controller) {
        _disposeController();
        setState(() => _failed = true);
      }
    }
  }

  void _onTick() {
    final c = _controller;
    if (c == null || !_ready) return;
    final v = c.value;
    if (v.hasError) {
      // Not inside the controller's own notification.
      Future.microtask(() {
        if (!mounted || _controller != c) return;
        _disposeController();
        setState(() => _failed = true);
      });
      return;
    }
    final ended = !widget.loop &&
        v.duration > Duration.zero &&
        v.position >= v.duration - const Duration(milliseconds: 200) &&
        !v.isPlaying;
    if (ended && !_finishedSent) {
      _finishedSent = true;
      Future.microtask(() {
        if (mounted) widget.onFinished?.call();
      });
    }
  }

  void _sync() {
    if (!mounted) return;
    if (_shouldPlay) {
      if (_controller == null) {
        _ensureController();
        return;
      }
      if (!_ready) return;
      final c = _controller!;
      if (!c.value.isPlaying) {
        // Start over when coming back to a finished video.
        if (c.value.duration > Duration.zero &&
            c.value.position >= c.value.duration - const Duration(milliseconds: 200)) {
          c.seekTo(Duration.zero);
        }
        _finishedSent = false;
        BannerVideoSound._audible.value = this;
        _applyVolume();
        c.play();
      }
    } else {
      final c = _controller;
      if (c != null && c.value.isPlaying) c.pause();
      if (BannerVideoSound._audible.value == this) {
        BannerVideoSound._audible.value = null;
      }
    }
  }

  void _applyVolume() {
    final c = _controller;
    if (c == null || !_ready) return;
    final heard = !BannerVideoSound.muted.value && BannerVideoSound._audible.value == this;
    c.setVolume(heard ? 1.0 : 0.0);
  }

  void _disposeController() {
    final c = _controller;
    _controller = null;
    _ready = false;
    if (c != null) {
      c.removeListener(_onTick);
      c.dispose();
    }
    if (BannerVideoSound._audible.value == this) {
      BannerVideoSound._audible.value = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    BannerVideoSound.muted.removeListener(_applyVolume);
    BannerVideoSound._audible.removeListener(_applyVolume);
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    final showVideo = _ready && c != null && !_failed;

    return VisibilityDetector(
      key: _visibilityKey,
      onVisibilityChanged: (info) {
        final visible = info.visibleFraction >= 0.6;
        if (visible != _visible) {
          _visible = visible;
          _sync();
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Cover picture: shown until the video is ready (and if it fails).
          if (widget.coverUrl.isNotEmpty)
            CachedNetworkImage(
              imageUrl: widget.coverUrl,
              fit: BoxFit.contain,
              placeholder: (_, __) => Container(color: Colors.black12),
              errorWidget: (_, __, ___) => Container(color: Colors.black12),
            )
          else
            Container(color: Colors.black),
          if (showVideo)
            Container(
              color: Colors.black,
              child: FittedBox(
                fit: BoxFit.contain,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: c.value.size.width > 0 ? c.value.size.width : 16,
                  height: c.value.size.height > 0 ? c.value.size.height : 9,
                  child: VideoPlayer(c),
                ),
              ),
            ),
          if (!showVideo && !_failed && _shouldPlay)
            const Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
              ),
            ),
          if (showVideo)
            Positioned(
              right: 8,
              bottom: 8,
              child: ValueListenableBuilder<bool>(
                valueListenable: BannerVideoSound.muted,
                builder: (context, muted, _) => Semantics(
                  button: true,
                  label: muted ? 'Unmute' : 'Mute',
                  child: Material(
                    color: Colors.black.withOpacity(0.45),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => BannerVideoSound.muted.value = !muted,
                      child: Padding(
                        padding: const EdgeInsets.all(7),
                        child: Icon(
                          muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
