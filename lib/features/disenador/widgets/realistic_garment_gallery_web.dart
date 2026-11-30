import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:sora_app/models/diseno_personalizado.dart';
import 'package:web/web.dart' as web;

@JS('soraUpdateGarmentView')
external void _soraUpdateGarmentView(
  String containerId,
  String src,
  String main,
  String accent,
  String sleeves,
  String collar,
  String fabric,
);

class RealisticGarmentGallery extends StatefulWidget {
  final DisenoPersonalizado diseno;

  const RealisticGarmentGallery({super.key, required this.diseno});

  @override
  State<RealisticGarmentGallery> createState() => _RealisticGarmentGalleryState();
}

class _RealisticGarmentGalleryState extends State<RealisticGarmentGallery> {
  static int _nextId = 0;
  late final String _viewType;
  late final String _containerId;

  @override
  void initState() {
    super.initState();
    final id = _nextId++;
    _viewType = 'sora-garment-gallery-$id';
    _containerId = 'sora-garment-container-$id';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return _createGallery(viewId, _containerId, widget.diseno);
    });
  }

  @override
  void didUpdateWidget(covariant RealisticGarmentGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateView());
  }

  web.HTMLElement _createGallery(
    int viewId,
    String containerId,
    DisenoPersonalizado design,
  ) {
    final root = web.document.createElement('div') as web.HTMLElement
      ..id = containerId;
    root.className = 'sora-3d-stage';
    root.style
      ..setProperty('width', '100%')
      ..setProperty('height', '100%')
      ..setProperty('overflow', 'hidden')
      ..setProperty('border-radius', '12px')
      ..setProperty('background', 'radial-gradient(circle at 50% 24%, #ffffff 0%, #edf1f3 46%, #d6dde0 100%)')
      ..setProperty('box-shadow', 'inset 0 1px 0 rgba(255,255,255,.88), inset 0 -28px 36px rgba(37,51,56,.12)');

    final viewer = web.document.createElement('model-viewer')
      ..id = 'sora-garment-$viewId';
    viewer
      ..setAttribute('src', _modelUrl(design.prenda))
      ..setAttribute('alt', design.prenda.label)
      ..setAttribute('camera-controls', '')
      ..setAttribute('camera-orbit', '0deg 72deg auto')
      ..setAttribute('camera-target', 'auto auto auto')
      ..setAttribute('min-camera-orbit', 'auto 42deg 65%')
      ..setAttribute('max-camera-orbit', 'auto 125deg 180%')
      ..setAttribute('environment-image', 'neutral')
      ..setAttribute('shadow-intensity', '1.65')
      ..setAttribute('shadow-softness', '0.92')
      ..setAttribute('exposure', '1.18')
      ..setAttribute('tone-mapping', 'aces')
      ..setAttribute('interaction-prompt', 'none')
      ..setAttribute('loading', 'eager')
      ..setAttribute(
        'style',
        'display:block;width:100%;height:100%;background:transparent;--poster-color:transparent;touch-action:pan-y;',
      );
    root.append(viewer);
    final hint = web.document.createElement('div') as web.HTMLElement
      ..textContent = 'Arrastra para explorar'
      ..style.setProperty('position', 'absolute')
      ..style.setProperty('left', '50%')
      ..style.setProperty('bottom', '12px')
      ..style.setProperty('transform', 'translateX(-50%)')
      ..style.setProperty('padding', '5px 10px')
      ..style.setProperty('border-radius', '999px')
      ..style.setProperty('background', 'rgba(30, 43, 48, .68)')
      ..style.setProperty('color', '#ffffff')
      ..style.setProperty('font', '600 10px system-ui, sans-serif')
      ..style.setProperty('pointer-events', 'none')
      ..style.setProperty('letter-spacing', '.02em');
    root.style.setProperty('position', 'relative');
    root.append(hint);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateView());
    return root;
  }

  String _modelUrl(TipoPrenda type) {
    final filename = switch (type) {
      TipoPrenda.polo => 'polo_sora.glb',
      TipoPrenda.casaca => 'casaca_sora.glb',
      TipoPrenda.polera => 'polera_customizable.glb',
      TipoPrenda.camisa => 'camisa_sora.glb',
      TipoPrenda.pantalon => 'pantalon_sora.glb',
      TipoPrenda.short => 'short_sora.glb',
      TipoPrenda.falda => 'falda.glb',
      TipoPrenda.vestido => 'vestido.glb',
      TipoPrenda.buzo => 'buzo.glb',
      TipoPrenda.uniforme => 'camisa.glb',
    };
    return Uri.base.resolve('assets/assets/models/$filename').toString();
  }

  String _hex(Color color) {
    final digits = (color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '#' + digits;
  }

  void _updateView() {
    final args = <String, Object>{
      'main': _hex(widget.diseno.colorPrincipal),
      'accent': _hex(widget.diseno.colorAccento),
      'sleeves': _hex(widget.diseno.colorMangas),
      'collar': _hex(widget.diseno.colorCuello),
    };
    try {
      _soraUpdateGarmentView(
        _containerId,
        _modelUrl(widget.diseno.prenda),
        args['main']! as String,
        args['accent']! as String,
        args['sleeves']! as String,
        args['collar']! as String,
        widget.diseno.tela.name,
      );
    } catch (_) {
      // The JS bridge may load just after this widget; model-load events reapply colors.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE8EEF0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Expanded(
            child: HtmlElementView(
              viewType: _viewType,
              onPlatformViewCreated: (_) => _updateView(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 7, top: 3),
            child: Text(
              'Modelos 3D: vinish.dev · CC BY 4.0',
              style: TextStyle(fontSize: 9, color: Color(0xFF6F6259)),
            ),
          ),
        ],
      ),
    );
  }
}



