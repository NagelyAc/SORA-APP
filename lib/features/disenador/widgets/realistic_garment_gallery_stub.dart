import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:sora_app/models/diseno_personalizado.dart';

class RealisticGarmentGallery extends StatelessWidget {
  final DisenoPersonalizado diseno;

  const RealisticGarmentGallery({super.key, required this.diseno});

  String _modelFile(TipoPrenda type) => switch (type) {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF34393C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Expanded(
            child: ModelViewer(
              src: 'assets/models/${_modelFile(diseno.prenda)}',
              alt: diseno.prenda.label,
              backgroundColor: const Color(0xFF34393C),
              cameraControls: true,
              cameraOrbit: '0deg 72deg auto',
              environmentImage: 'neutral',
              shadowIntensity: 1.65,
              shadowSoftness: 0.92,
              exposure: 1.18,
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
