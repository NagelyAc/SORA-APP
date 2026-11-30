import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sora_app/core/theme/sora_colors.dart';
import 'realistic_garment_gallery_stub.dart'
    if (dart.library.html) 'realistic_garment_gallery_web.dart'
    as realistic;
import 'package:sora_app/models/diseno_personalizado.dart';

/// Vista previa 3D interactiva de las prendas de SORA.
/// Es un modelo estilizado construido con mallas extruidas: permite rotar,
/// cambiar las piezas y conservar los controles actuales del diseñador.
class PreviewPrenda extends StatefulWidget {
  final DisenoPersonalizado diseno;

  const PreviewPrenda({super.key, required this.diseno});

  @override
  State<PreviewPrenda> createState() => _PreviewPrendaState();
}

class _PreviewPrendaState extends State<PreviewPrenda> {
  double _yaw = -0.22;
  double _pitch = 0.04;
  ui.Image? _logoImage;

  @override
  void initState() {
    super.initState();
    _loadLogo();
  }

  @override
  void didUpdateWidget(covariant PreviewPrenda oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.diseno.logoBytes != widget.diseno.logoBytes ||
        oldWidget.diseno.logoPath != widget.diseno.logoPath) {
      _loadLogo();
    }
  }

  Future<void> _loadLogo() async {
    try {
      Uint8List? bytes = widget.diseno.logoBytes;
      if (bytes == null &&
          !kIsWeb &&
          widget.diseno.logoPath != null &&
          widget.diseno.logoPath!.isNotEmpty) {
        bytes = await File(widget.diseno.logoPath!).readAsBytes();
      }
      if (bytes == null || bytes.isEmpty) {
        if (mounted) setState(() => _logoImage = null);
        return;
      }

      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      final previous = _logoImage;
      setState(() => _logoImage = frame.image);
      previous?.dispose();
    } catch (_) {
      if (mounted) setState(() => _logoImage = null);
    }
  }

  @override
  void dispose() {
    _logoImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      return realistic.RealisticGarmentGallery(diseno: widget.diseno);
    }
    return Container(
      decoration: BoxDecoration(color: SoraColors.background),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (details) => setState(() {
                    _yaw += details.delta.dx * 0.012;
                    _pitch = (_pitch + details.delta.dy * 0.008)
                        .clamp(-0.42, 0.42)
                        .toDouble();
                  }),
                  onDoubleTap: () => setState(() {
                    _yaw = -0.22;
                    _pitch = 0.04;
                  }),
                  child: CustomPaint(
                    size: Size(constraints.maxWidth, constraints.maxHeight),
                    painter: _Garment3DPainter(
                      design: widget.diseno,
                      yaw: _yaw,
                      pitch: _pitch,
                      logoImage: _logoImage,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Garment3DPainter extends CustomPainter {
  final DisenoPersonalizado design;
  final double yaw;
  final double pitch;
  final ui.Image? logoImage;

  _Garment3DPainter({
    required this.design,
    required this.yaw,
    required this.pitch,
    required this.logoImage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final scale = math.min(size.width * 0.43, size.height * 0.39);
    final camera = _Camera(size, scale, yaw, pitch);
    final center = Offset(size.width / 2, size.height / 2 + scale * 0.02);

    final shadowPaint = Paint()
      ..color = const Color(0x0D292522)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, size.height * 0.88),
        width: scale * 1.45,
        height: scale * 0.20,
      ),
      shadowPaint,
    );

    final builder = _GarmentBuilder(design)..build();
    final renderFaces = builder.faces.map((face) {
      final transformed = face.vertices.map(camera.transform).toList();
      final depth =
          transformed.fold<double>(0, (sum, vertex) => sum + vertex.depth) /
          transformed.length;
      return _RenderFace(face, transformed, depth);
    }).toList()..sort((a, b) => a.depth.compareTo(b.depth));

    for (final rendered in renderFaces) {
      final path = Path()
        ..moveTo(
          rendered.vertices.first.screen.dx,
          rendered.vertices.first.screen.dy,
        );
      for (final vertex in rendered.vertices.skip(1)) {
        path.lineTo(vertex.screen.dx, vertex.screen.dy);
      }
      path.close();

      canvas.drawPath(path, Paint()..color = rendered.face.color);
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0x342B1C14)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }

    _drawLogo(canvas, camera, center, scale);
    _drawHighlights(canvas, camera, builder, center, scale);
  }

  void _drawLogo(Canvas canvas, _Camera camera, Offset center, double scale) {
    if (!design.tieneLogoOTexto) return;

    final frontVisible = math.cos(yaw) >= 0;
    if (design.posicionLogo == PosicionLogo.espalda && frontVisible) return;
    if (design.posicionLogo != PosicionLogo.espalda && !frontVisible) return;

    final lower = design.prenda.categoria == CategoriaPrenda.inferior;
    final x = switch (design.posicionLogo) {
      PosicionLogo.pecho => lower ? -0.18 : -0.19,
      PosicionLogo.espalda => 0.0,
      PosicionLogo.mangas => -0.58,
    };
    final y = switch (design.posicionLogo) {
      PosicionLogo.pecho => lower ? 0.42 : 0.56,
      PosicionLogo.espalda => lower ? 0.60 : 0.82,
      PosicionLogo.mangas => 0.53,
    };
    final z = frontVisible ? 0.145 : -0.145;
    final point = camera.transform(_Point3(x, y, z)).screen;
    final foreshortening = math.max(0.28, math.cos(yaw).abs());
    final logoSize =
        switch (design.tamanoLogo) {
          TamanoLogo.pequeno => 15.0,
          TamanoLogo.mediano => 24.0,
          TamanoLogo.grande => 34.0,
        } *
        (scale / 80) *
        foreshortening;

    final rect = Rect.fromCenter(
      center: point,
      width: logoSize,
      height: logoSize,
    );
    if (logoImage != null) {
      canvas.drawImageRect(
        logoImage!,
        Rect.fromLTWH(
          0,
          0,
          logoImage!.width.toDouble(),
          logoImage!.height.toDouble(),
        ),
        rect,
        Paint()..filterQuality = FilterQuality.high,
      );
      return;
    }

    final badge = RRect.fromRectAndRadius(rect, const Radius.circular(3));
    canvas.drawRRect(badge, Paint()..color = const Color(0xFFF9F5EF));
    canvas.drawRRect(
      badge,
      Paint()
        ..color = design.tecnicaLogo == TecnicaConfeccion.bordado
            ? SoraColors.tertiary
            : SoraColors.onBackground
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final label = design.textoLogo.trim().isNotEmpty
        ? design.textoLogo.trim().substring(
            0,
            math.min(4, design.textoLogo.trim().length),
          )
        : 'S';
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: SoraColors.onBackground,
          fontSize: math.max(6, logoSize * 0.38),
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: logoSize);
    painter.paint(
      canvas,
      Offset(point.dx - painter.width / 2, point.dy - painter.height / 2),
    );
  }

  void _drawHighlights(
    Canvas canvas,
    _Camera camera,
    _GarmentBuilder builder,
    Offset center,
    double scale,
  ) {
    final top =
        design.prenda.categoria == CategoriaPrenda.superior ||
        design.prenda.categoria == CategoriaPrenda.vestido ||
        design.prenda.categoria == CategoriaPrenda.uniforme;
    final zipOrPlacket =
        design.prenda == TipoPrenda.casaca ||
        design.prenda == TipoPrenda.camisa ||
        design.prenda == TipoPrenda.polera;
    if (top && zipOrPlacket && math.cos(yaw) >= 0) {
      final a = camera.transform(const _Point3(0, 1.03, 0.153)).screen;
      final b = camera.transform(const _Point3(0, -0.58, 0.153)).screen;
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = const Color(0x886C4836)
          ..strokeWidth = 1.6,
      );
    }

    if (design.tieneBolsilloPecho && top && math.cos(yaw) >= 0) {
      final p = camera.transform(const _Point3(0.24, 0.24, 0.155)).screen;
      final pocket = Rect.fromCenter(
        center: p,
        width: scale * 0.26,
        height: scale * 0.19,
      );
      canvas.drawRect(
        pocket,
        Paint()
          ..color = design.colorAccento.withValues(alpha: 0.32)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    if (design.tieneBolsilloLateral &&
        design.prenda.categoria == CategoriaPrenda.inferior &&
        math.cos(yaw) >= 0) {
      final p = camera.transform(const _Point3(-0.35, 0.18, 0.155)).screen;
      final pocket = Rect.fromCenter(
        center: p,
        width: scale * 0.22,
        height: scale * 0.26,
      );
      canvas.drawRect(
        pocket,
        Paint()
          ..color = design.colorAccento.withValues(alpha: 0.32)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Garment3DPainter oldDelegate) =>
      oldDelegate.design != design ||
      oldDelegate.yaw != yaw ||
      oldDelegate.pitch != pitch ||
      oldDelegate.logoImage != logoImage;
}

class _GarmentBuilder {
  final DisenoPersonalizado design;
  final List<_Face3> faces = [];

  _GarmentBuilder(this.design);

  void build() {
    switch (design.prenda.categoria) {
      case CategoriaPrenda.superior:
        _buildTop(top: 1.22, bottom: -0.96);
        break;
      case CategoriaPrenda.inferior:
        _buildBottom(top: 1.05);
        break;
      case CategoriaPrenda.vestido:
        _buildDress();
        break;
      case CategoriaPrenda.uniforme:
        _buildTop(top: 1.22, bottom: 0.05);
        _buildBottom(top: 0.08);
        break;
    }
  }

  void _buildTop({required double top, required double bottom}) {
    final longSleeve =
        design.prenda == TipoPrenda.casaca ||
        design.prenda == TipoPrenda.camisa ||
        design.prenda == TipoPrenda.polera ||
        design.prenda == TipoPrenda.buzo ||
        design.prenda == TipoPrenda.uniforme;
    final sleeveEnd = longSleeve ? bottom + 0.05 : 0.38;

    final leftSleeve = <Offset>[
      const Offset(-0.49, 0.91),
      const Offset(-0.86, 0.66),
      Offset(-0.72, sleeveEnd),
      Offset(-0.51, sleeveEnd),
      const Offset(-0.35, 0.54),
    ];
    final rightSleeve = leftSleeve.map((p) => Offset(-p.dx, p.dy)).toList();
    final body = <Offset>[
      Offset(-0.49, top - 0.31),
      Offset(-0.30, top - 0.07),
      Offset(-0.17, top),
      Offset(0, top - 0.12),
      Offset(0.17, top),
      Offset(0.30, top - 0.07),
      Offset(0.49, top - 0.31),
      Offset(0.43, bottom),
      Offset(-0.43, bottom),
    ];

    if (design.prenda.categoria != CategoriaPrenda.vestido) {
      solid(leftSleeve, design.colorMangas, z: -0.015, depth: 0.20);
      solid(rightSleeve, design.colorMangas, z: -0.015, depth: 0.20);
    }
    solid(body, design.colorPrincipal, z: 0, depth: 0.24);
    _addPanel(body, top, bottom);

    final neckAccent = <Offset>[
      Offset(-0.17, top),
      Offset(0, top - 0.12),
      Offset(0.17, top),
      Offset(0.11, top - 0.20),
      Offset(0, top - 0.25),
      Offset(-0.11, top - 0.20),
    ];
    solid(neckAccent, design.colorCuello, z: 0.04, depth: 0.085);

    if (design.prenda == TipoPrenda.polera) {
      final hood = <Offset>[
        Offset(-0.19, top - 0.02),
        Offset(-0.16, top + 0.22),
        Offset(0, top + 0.30),
        Offset(0.16, top + 0.22),
        Offset(0.19, top - 0.02),
        Offset(0.12, top - 0.16),
        Offset(-0.12, top - 0.16),
      ];
      solid(hood, design.colorMangas, z: -0.13, depth: 0.12);
      final pocket = <Offset>[
        Offset(-0.25, bottom + 0.46),
        Offset(0.25, bottom + 0.46),
        Offset(0.21, bottom + 0.20),
        Offset(-0.21, bottom + 0.20),
      ];
      solid(pocket, design.colorAccento, z: 0.125, depth: 0.012);
    }

    if (design.prenda == TipoPrenda.camisa) {
      final collarLeft = <Offset>[
        Offset(-0.17, top),
        Offset(-0.02, top - 0.28),
        Offset(-0.26, top - 0.20),
      ];
      final collarRight = collarLeft.map((p) => Offset(-p.dx, p.dy)).toList();
      solid(collarLeft, design.colorCuello, z: 0.065, depth: 0.04);
      solid(collarRight, design.colorCuello, z: 0.065, depth: 0.04);
    }

    if (design.tieneCierreMetal || design.tieneCierrePlastico) {
      final zipper = <Offset>[
        Offset(-0.025, top - 0.18),
        Offset(0.025, top - 0.18),
        Offset(0.025, bottom + 0.04),
        Offset(-0.025, bottom + 0.04),
      ];
      solid(zipper, const Color(0xFFC5A575), z: 0.135, depth: 0.009);
    }

    if (design.tieneBolsilloPecho && design.prenda != TipoPrenda.polera) {
      final pocket = <Offset>[
        const Offset(0.16, 0.32),
        const Offset(0.36, 0.32),
        const Offset(0.36, 0.08),
        const Offset(0.16, 0.08),
      ];
      solid(pocket, design.colorAccento, z: 0.132, depth: 0.012);
    }
  }

  void _buildBottom({required double top}) {
    switch (design.prenda) {
      case TipoPrenda.falda:
        final bottom = design.largo == LargoPrenda.corto
            ? -0.25
            : design.largo == LargoPrenda.midi
            ? -0.80
            : -1.28;
        final skirt = <Offset>[
          Offset(-0.39, top),
          Offset(0.39, top),
          Offset(0.61, bottom),
          Offset(-0.61, bottom),
        ];
        solid(skirt, design.colorPrincipal, z: 0, depth: 0.21);
        solid(
          [
            Offset(-0.40, top - 0.02),
            Offset(0.40, top - 0.02),
            Offset(0.37, top - 0.18),
            Offset(-0.37, top - 0.18),
          ],
          design.colorCuello,
          z: 0.12,
          depth: 0.06,
        );
        _addBottomPanel(skirt, top, bottom);
        break;
      case TipoPrenda.short:
        _buildLegs(top: top, bottom: -0.36);
        break;
      default:
        _buildLegs(top: top, bottom: -1.30);
        break;
    }

    if (design.tieneBolsilloLateral) {
      solid(
        [
          const Offset(-0.47, 0.35),
          const Offset(-0.22, 0.35),
          const Offset(-0.22, 0.02),
          const Offset(-0.47, 0.02),
        ],
        design.colorAccento,
        z: 0.135,
        depth: 0.018,
      );
    }
    if (design.tieneBolsilloInterno) {
      solid(
        [
          const Offset(0.16, 0.35),
          const Offset(0.34, 0.35),
          const Offset(0.34, 0.08),
          const Offset(0.16, 0.08),
        ],
        design.colorCuello,
        z: 0.136,
        depth: 0.015,
      );
    }
  }

  void _buildLegs({required double top, required double bottom}) {
    final waistTop = design.tipoCintura == TipoCintura.tiroAlto
        ? top + 0.14
        : top;
    final waistbandColor = design.colorCuello;
    final left = <Offset>[
      Offset(-0.45, waistTop),
      Offset(-0.02, waistTop),
      const Offset(-0.08, 0.02),
      Offset(-0.16, bottom),
      Offset(-0.55, bottom),
      const Offset(-0.52, -0.08),
    ];
    final right = left.map((p) => Offset(-p.dx, p.dy)).toList();

    solid(left, design.colorPrincipal, z: -0.01, depth: 0.22);
    solid(right, design.colorPrincipal, z: -0.01, depth: 0.22);
    solid(
      [
        Offset(-0.45, waistTop),
        Offset(0.45, waistTop),
        Offset(0.42, waistTop - 0.18),
        Offset(-0.42, waistTop - 0.18),
      ],
      waistbandColor,
      z: 0.02,
      depth: 0.24,
    );
    _addBottomPanel(left, waistTop, bottom);
    _addBottomPanel(right, waistTop, bottom);
  }

  void _buildDress() {
    final bodiceBottom = 0.12;
    _buildTop(top: 1.20, bottom: bodiceBottom);

    if (design.tipoManga != TipoManga.sinMangas) {
      final long = design.tipoManga == TipoManga.larga;
      final endY = long ? -0.18 : 0.38;
      final leftSleeve = <Offset>[
        const Offset(-0.49, 0.91),
        const Offset(-0.84, 0.66),
        Offset(-0.70, endY),
        Offset(-0.51, endY),
        const Offset(-0.35, 0.54),
      ];
      solid(leftSleeve, design.colorMangas, z: 0.015, depth: 0.18);
      solid(
        leftSleeve.map((p) => Offset(-p.dx, p.dy)).toList(),
        design.colorMangas,
        z: 0.015,
        depth: 0.18,
      );
    }

    final skirtBottom = design.largo == LargoPrenda.corto
        ? -0.55
        : design.largo == LargoPrenda.midi
        ? -0.95
        : -1.35;
    final skirt = <Offset>[
      Offset(-0.28, bodiceBottom),
      Offset(0.28, bodiceBottom),
      Offset(0.65, skirtBottom),
      Offset(-0.65, skirtBottom),
    ];
    solid(skirt, design.colorPrincipal, z: -0.005, depth: 0.21);
    _addBottomPanel(skirt, bodiceBottom, skirtBottom);

    final accentWaist = <Offset>[
      const Offset(-0.30, 0.18),
      const Offset(0.30, 0.18),
      const Offset(0.31, 0.06),
      const Offset(-0.31, 0.06),
    ];
    solid(accentWaist, design.colorAccento, z: 0.135, depth: 0.015);
  }

  void _addPanel(List<Offset> body, double top, double bottom) {
    if (design.panel == TipoPanel.liso) return;
    final frontZ = 0.126;
    final backZ = -0.126;
    switch (design.panel) {
      case TipoPanel.liso:
        return;
      case TipoPanel.dividido:
        patch(
          [
            Offset(0.02, top - 0.18),
            Offset(0.29, top - 0.18),
            Offset(0.40, bottom + 0.03),
            Offset(0.02, bottom + 0.03),
          ],
          design.colorAccento,
          zFront: frontZ,
          zBack: backZ,
        );
        break;
      case TipoPanel.diagonal:
        patch(
          [
            Offset(-0.34, top - 0.16),
            Offset(-0.12, top - 0.18),
            Offset(0.36, bottom + 0.15),
            Offset(0.14, bottom + 0.17),
          ],
          design.colorAccento,
          zFront: frontZ,
          zBack: backZ,
        );
        break;
      case TipoPanel.rayas:
        for (final x in [-0.22, -0.07, 0.08, 0.23]) {
          patch(
            [
              Offset(x, top - 0.18),
              Offset(x + 0.045, top - 0.18),
              Offset(x + 0.045, bottom + 0.02),
              Offset(x, bottom + 0.02),
            ],
            design.colorAccento,
            zFront: frontZ,
            zBack: backZ,
          );
        }
        break;
    }
  }

  void _addBottomPanel(List<Offset> part, double top, double bottom) {
    if (design.panel == TipoPanel.liso) return;
    final frontZ = 0.116;
    final backZ = -0.116;
    if (design.panel == TipoPanel.rayas) {
      for (final x in [-0.35, 0.27]) {
        patch(
          [
            Offset(x, top - 0.18),
            Offset(x + 0.05, top - 0.18),
            Offset(x + 0.05, bottom + 0.01),
            Offset(x, bottom + 0.01),
          ],
          design.colorAccento,
          zFront: frontZ,
          zBack: backZ,
        );
      }
    } else if (design.panel == TipoPanel.diagonal) {
      patch(
        [
          Offset(-0.40, top - 0.12),
          Offset(-0.20, top - 0.14),
          Offset(0.42, bottom + 0.16),
          Offset(0.20, bottom + 0.18),
        ],
        design.colorAccento,
        zFront: frontZ,
        zBack: backZ,
      );
    } else if (design.panel == TipoPanel.dividido) {
      patch(
        [
          Offset(0.02, top - 0.18),
          Offset(0.42, top - 0.18),
          Offset(0.52, bottom + 0.02),
          Offset(0.02, bottom + 0.02),
        ],
        design.colorAccento,
        zFront: frontZ,
        zBack: backZ,
      );
    }
  }

  void patch(
    List<Offset> points,
    Color color, {
    required double zFront,
    required double zBack,
  }) {
    solid(
      points,
      color,
      z: (zFront + zBack) / 2,
      depth: (zFront - zBack).abs(),
    );
  }

  void solid(
    List<Offset> points,
    Color color, {
    double z = 0,
    double depth = 0.18,
  }) {
    if (points.length < 3) return;
    final frontZ = z + depth / 2;
    final backZ = z - depth / 2;
    final front = points.map((p) => _Point3(p.dx, p.dy, frontZ)).toList();
    final back = points.map((p) => _Point3(p.dx, p.dy, backZ)).toList();

    faces.add(_Face3(front, color));
    faces.add(_Face3(back, Color.lerp(color, Colors.black, 0.28)!));

    for (var i = 0; i < points.length; i++) {
      final next = (i + 1) % points.length;
      faces.add(
        _Face3([
          front[i],
          front[next],
          back[next],
          back[i],
        ], Color.lerp(color, Colors.black, 0.18)!),
      );
    }
  }
}

class _Point3 {
  final double x;
  final double y;
  final double z;

  const _Point3(this.x, this.y, this.z);
}

class _Face3 {
  final List<_Point3> vertices;
  final Color color;

  const _Face3(this.vertices, this.color);
}

class _Camera {
  final Size size;
  final double scale;
  final double yaw;
  final double pitch;

  _Camera(this.size, this.scale, this.yaw, this.pitch);

  _CameraVertex transform(_Point3 point) {
    final cosYaw = math.cos(yaw);
    final sinYaw = math.sin(yaw);
    final x = point.x * cosYaw + point.z * sinYaw;
    final z = -point.x * sinYaw + point.z * cosYaw;
    final cosPitch = math.cos(pitch);
    final sinPitch = math.sin(pitch);
    final y2 = point.y * cosPitch - z * sinPitch;
    final depth = point.y * sinPitch + z * cosPitch;
    final focal = math.min(size.width, size.height) * 3.2;
    final perspective =
        focal / (focal - depth * scale).clamp(focal * 0.55, focal * 1.4);
    final projectedScale = scale * perspective;
    return _CameraVertex(
      depth,
      Offset(
        size.width / 2 + x * projectedScale,
        size.height / 2 + projectedScale * 0.02 - y2 * projectedScale,
      ),
    );
  }
}

class _CameraVertex {
  final double depth;
  final Offset screen;

  const _CameraVertex(this.depth, this.screen);
}

class _RenderFace {
  final _Face3 face;
  final List<_CameraVertex> vertices;
  final double depth;

  const _RenderFace(this.face, this.vertices, this.depth);
}
