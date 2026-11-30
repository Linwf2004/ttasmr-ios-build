import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// Liquid Glass（shader 版）。
///
/// 原理：
///   1. 用 `RenderRepaintBoundary.toImage()` 把**背景内容**截成 `ui.Image`
///   2. 把该图作为 `sampler2D` 传给 fragment shader
///   3. shader 对背景做「法线折射采样 + 边缘模糊」，产生真实扭曲
///
/// 与纯 `BackdropFilter` 的区别：
///   BackdropFilter 只做高斯模糊，没有背景弯曲；
///   这里通过 SDF 梯度偏移采样，玻璃边缘会产生透镜般的形变。
///
/// 用法：
///   Stack(
///     children: [
///       background,                       // 要被折射的内容
///       LiquidGlassShader(
///         backdropKey: _bgKey,            // 指向 background 的 RepaintBoundary
///         child: ...,
///       ),
///     ],
///   )
class LiquidGlassShader extends StatefulWidget {
  const LiquidGlassShader({
    Key? key,
    required this.backdropKey,
    required this.child,
    this.radius = 24,
    this.borderWidth = 1.2,
    this.refraction = 8.0,
    this.blurRadius = 1.4,
    this.highlight = 0.55,
    this.tintOpacity = 0.10,
    this.tint,
    this.accent,
    this.padding,
    this.animate = false,
  }) : super(key: key);

  /// 指向背景 RepaintBoundary 的 GlobalKey。
  final GlobalKey backdropKey;

  final Widget child;
  final double radius;
  final double borderWidth;
  final double refraction;
  final double blurRadius;
  final double highlight;
  final double tintOpacity;
  final Color? tint;
  final Color? accent;
  final EdgeInsetsGeometry? padding;

  /// 是否启用轻微动态（时间 uniform 推进）。
  final bool animate;

  @override
  State<LiquidGlassShader> createState() => _LiquidGlassShaderState();
}

class _LiquidGlassShaderState extends State<LiquidGlassShader>
    with SingleTickerProviderStateMixin {
  ui.FragmentShader? _shader;
  ui.Image? _backdrop;
  bool _shaderReady = false;
  bool _capturing = false;
  Ticker? _ticker;
  double _time = 0;

  @override
  void initState() {
    super.initState();
    _loadShader();
    WidgetsBinding.instance.addPostFrameCallback((_) => _capture());
    if (widget.animate) {
      _ticker = createTicker((e) {
        setState(() => _time = e.inMilliseconds / 1000.0);
      });
      _ticker!.start();
    }
  }

  Future<void> _loadShader() async {
    try {
      final program = await ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
      final shader = program.fragmentShader();
      if (!mounted) return;
      setState(() {
        _shader = shader;
        _shaderReady = true;
      });
    } catch (e) {
      // shader 加载失败时静默降级（仍显示背景，只是没有折射）
      debugPrint('[LiquidGlassShader] load failed: $e');
    }
  }

  /// 截取背景内容。
  Future<void> _capture() async {
    if (_capturing) return;
    _capturing = true;
    try {
      final ctx = widget.backdropKey.currentContext;
      final boundary = ctx?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final dpr = MediaQuery.of(context).devicePixelRatio;
      final img = await boundary.toImage(pixelRatio: dpr.clamp(1.0, 3.0));
      if (!mounted) {
        img.dispose();
        return;
      }
      setState(() {
        _backdrop?.dispose();
        _backdrop = img;
      });
    } catch (e) {
      debugPrint('[LiquidGlassShader] capture failed: $e');
    } finally {
      _capturing = false;
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _backdrop?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = widget.tint ?? (isDark ? Colors.black : Colors.white);
    final accent = widget.accent ?? const Color(0xFFEF8FA6);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        // 触发重截（尺寸变化后背景位置变了）
        if (_backdrop != null && mounted && !_capturing) {
          final targetH = size.height * MediaQuery.of(context).devicePixelRatio;
          if ((_backdrop!.height - targetH).abs() > 4) {
            WidgetsBinding.instance
                .addPostFrameCallback((_) => _capture());
          }
        }

        Widget content = Padding(
          padding: widget.padding ?? EdgeInsets.zero,
          child: widget.child,
        );

        if (!_shaderReady || _shader == null || _backdrop == null) {
          // 降级：模糊 + 染色（与原 LiquidGlass 一致）
          return ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.radius),
                  color: tint.withOpacity(widget.tintOpacity),
                ),
                child: content,
              ),
            ),
          );
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: CustomPaint(
            painter: _GlassPainter(
              shader: _shader!,
              backdrop: _backdrop!,
              size: size,
              radius: widget.radius,
              borderWidth: widget.borderWidth,
              refraction: widget.refraction,
              blurRadius: widget.blurRadius,
              highlight: widget.highlight,
              tintOpacity: widget.tintOpacity,
              tint: tint,
              accent: accent,
              time: _time,
            ),
            child: content,
          ),
        );
      },
    );
  }
}

class _GlassPainter extends CustomPainter {
  _GlassPainter({
    required this.shader,
    required this.backdrop,
    required this.size,
    required this.radius,
    required this.borderWidth,
    required this.refraction,
    required this.blurRadius,
    required this.highlight,
    required this.tintOpacity,
    required this.tint,
    required this.accent,
    required this.time,
  });

  final ui.FragmentShader shader;
  final ui.Image backdrop;
  final Size size;
  final double radius;
  final double borderWidth;
  final double refraction;
  final double blurRadius;
  final double highlight;
  final double tintOpacity;
  final Color tint;
  final Color accent;
  final double time;

  /// 把 Color 拆成 0..1 的 RGBA（兼容 Flutter 3.19 的 Color.value）。
  static List<double> _channels(Color c) {
    final v = c.value;
    return [ 
      ((v >> 16) & 0xFF) / 255.0,
      ((v >> 8) & 0xFF) / 255.0,
      (v & 0xFF) / 255.0,
      ((v >> 24) & 0xFF) / 255.0,
    ];
  }

  @override
  void paint(Canvas canvas, Size canvasSize) {
    // uniform 顺序必须与 shader 中声明一致
    var i = 0;
    void f(double v) => shader.setFloat(i++, v);

    f(canvasSize.width);      // uSize.x
    f(canvasSize.height);     // uSize.y
    f(radius);                // uRadius
    f(borderWidth);           // uBorderWidth
    f(refraction);            // uRefraction
    f(blurRadius);            // uBlurRadius
    f(highlight);             // uHighlight
    f(tintOpacity);           // uTintOpacity
    f(time);                  // uTime
    final tc = _channels(tint);
    f(tc[0]);                 // uTint.r
    f(tc[1]);
    f(tc[2]);
    f(tc[3]);
    final ac = _channels(accent);
    f(ac[0]);                 // uAccent.r
    f(ac[1]);
    f(ac[2]);
    f(ac[3]);

    shader.setImageSampler(0, backdrop);

    canvas.drawRect(
      Offset.zero & canvasSize,
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      old.backdrop != backdrop ||
      old.time != time ||
      old.size != size ||
      old.radius != radius ||
      old.refraction != refraction;
}

/// 便捷封装：自带背景截图的玻璃容器。
/// 用于「背景 + 玻璃」需要一起拿到的场景。
class GlassSurface extends StatefulWidget {
  const GlassSurface({
    Key? key,
    required this.background,
    required this.glassChild,
    this.radius = 24,
    this.alignment = Alignment.center,
  }) : super(key: key);

  final Widget background;
  final Widget glassChild;
  final double radius;
  final Alignment alignment;

  @override
  State<GlassSurface> createState() => _GlassSurfaceState();
}

class _GlassSurfaceState extends State<GlassSurface> {
  final _bgKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(key: _bgKey, child: widget.background),
        Align(
          alignment: widget.alignment,
          child: LiquidGlassShader(
            backdropKey: _bgKey,
            radius: widget.radius,
            animate: true,
            child: widget.glassChild,
          ),
        ),
      ],
    );
  }
}
