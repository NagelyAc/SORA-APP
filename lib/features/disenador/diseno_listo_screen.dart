import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sora_app/core/routes/sora_router.dart';
import 'package:sora_app/core/theme/sora_colors.dart';
import 'package:sora_app/features/disenador/disenador_provider.dart';
import 'package:sora_app/features/disenador/widgets/preview_prenda.dart';
import 'package:sora_app/models/diseno_personalizado.dart';

/// Previsualización final. Siempre muestra el estado real que vive en el
/// proveedor: modelo, colores libres, tela, logotipo y detalles elegidos.
class DisenoListoScreen extends StatelessWidget {
  const DisenoListoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DisenadorProvider>();
    final diseno = provider.diseno;

    return Scaffold(
      backgroundColor: SoraColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              onBack: () => context.pop(),
              onShare: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Compartir estará disponible al guardar el pedido.',
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    const Text(
                      'Visualización 3D',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Vista previa de tu diseño personalizado',
                      style: TextStyle(color: Color(0xFF786F68), fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    _ViewerCard(diseno: diseno),
                    const SizedBox(height: 20),
                    _ViewSelector(),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _Comparison(diseno: diseno),
                    ),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _Summary(
                        diseno: diseno,
                        onEdit: () => context.pop(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (provider.tieneTallerPreseleccionado) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _TallerChip(
                          nombre: provider.tallerPreseleccionado!.nombre,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: () => context.push(SoraRoutes.distribucionTallas),
                  style: FilledButton.styleFrom(
                    backgroundColor: SoraColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Confirmar diseño',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 12),
                      Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onShare;
  const _TopBar({required this.onBack, required this.onShare});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _CircleButton(icon: Icons.arrow_back_ios_new_rounded, onTap: onBack),
        _CircleButton(icon: Icons.ios_share_rounded, onTap: onShare),
      ],
    ),
  );
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: const CircleBorder(),
    elevation: 2,
    shadowColor: Colors.black12,
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Icon(icon, size: 22),
      ),
    ),
  );
}

class _ViewerCard extends StatelessWidget {
  final DisenoPersonalizado diseno;
  const _ViewerCard({required this.diseno});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 420,
    child: Stack(
      children: [
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: PreviewPrenda(diseno: diseno),
          ),
        ),
        Positioned(left: 24, top: 60, child: _InteractionPanel()),
        Positioned(right: 24, top: 80, child: _ColorRail(diseno: diseno)),
      ],
    ),
  );
}

class _InteractionPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .5),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Column(
      children: [
        _InteractionButton(icon: Icons.refresh, label: 'Girar'),
        const SizedBox(height: 16),
        _InteractionButton(icon: Icons.pan_tool_outlined, label: 'Mover'),
        const SizedBox(height: 16),
        _InteractionButton(icon: Icons.zoom_in, label: 'Acercar'),
        const SizedBox(height: 16),
        _InteractionButton(icon: Icons.zoom_out, label: 'Alejar'),
      ],
    ),
  );
}

class _InteractionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InteractionButton({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(
        icon,
        size: 22,
        color: SoraColors.onBackground.withValues(alpha: 0.7),
      ),
      const SizedBox(height: 4),
      Text(
        label,
        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w500),
      ),
    ],
  );
}

class _ColorRail extends StatelessWidget {
  final DisenoPersonalizado diseno;
  const _ColorRail({required this.diseno});

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFE9DED2),
      const Color(0xFF7A3E27),
      const Color(0xFF718160),
      const Color(0xFF1E2B3E),
      const Color(0xFF292522),
    ];
    return Column(
      children: colors
          .map(
            (color) => Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ViewSelector extends StatefulWidget {
  @override
  State<_ViewSelector> createState() => _ViewSelectorState();
}

class _ViewSelectorState extends State<_ViewSelector> {
  int _selected = 0;
  final views = [
    {'icon': Icons.checkroom, 'label': 'Frontal'},
    {'icon': Icons.checkroom, 'label': 'Posterior'},
    {'icon': Icons.checkroom, 'label': 'Lateral'},
    {'icon': Icons.refresh, 'label': '360°'},
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(views.length, (index) {
        final isSelected = _selected == index;
        return GestureDetector(
          onTap: () => setState(() => _selected = index),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF7A3E27) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? Colors.transparent : Colors.black12,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  views[index]['icon'] as IconData,
                  size: 16,
                  color: isSelected ? Colors.white : Colors.black,
                ),
                const SizedBox(width: 8),
                Text(
                  views[index]['label'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _Comparison extends StatelessWidget {
  final DisenoPersonalizado diseno;
  const _Comparison({required this.diseno});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Row(
        children: [
          Expanded(
            child: Text(
              'Referencia',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(
            child: Text(
              'Tu diseño 3D',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(child: _ReferenceCard(diseno: diseno)),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: const Icon(
              Icons.arrow_forward,
              size: 18,
              color: SoraColors.onBackground,
            ),
          ),
          Expanded(
            child: Container(
              height: 158,
              decoration: BoxDecoration(
                color: const Color(0xFFF3EEE7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: IgnorePointer(child: PreviewPrenda(diseno: diseno)),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

class _ReferenceCard extends StatelessWidget {
  final DisenoPersonalizado diseno;
  const _ReferenceCard({required this.diseno});

  @override
  Widget build(BuildContext context) {
    if (diseno.logoBytes != null && diseno.logoBytes!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.memory(diseno.logoBytes!, height: 158, fit: BoxFit.cover),
      );
    }
    return Container(
      height: 158,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SoraColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            color: SoraColors.primary,
            size: 29,
          ),
          SizedBox(height: 8),
          Text(
            'Sin imagen de referencia',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 3),
          Text(
            'Añádela al editar',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Color(0xFF786F68)),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final DisenoPersonalizado diseno;
  final VoidCallback onEdit;
  const _Summary({required this.diseno, required this.onEdit});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Resumen del diseño',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          GestureDetector(
            onTap: onEdit,
            child: const Row(
              children: [
                Text(
                  'Editar',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.edit_outlined, size: 14, color: Colors.black54),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _SummaryValue(
              icon: diseno.prenda.icono,
              title: 'Prenda',
              value: diseno.prenda.label,
            ),
            _SummaryValue(
              icon: Icons.texture_outlined,
              title: 'Tela',
              value: diseno.tela.label,
            ),
            _SummaryColors(diseno: diseno),
            const _SummaryValue(
              icon: Icons.straighten,
              title: 'Talla',
              value: 'M',
            ),
          ],
        ),
      ),
    ],
  );
}

class _SummaryValue extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  const _SummaryValue({
    required this.icon,
    required this.title,
    required this.value,
  });
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Icon(icon, size: 22, color: SoraColors.onBackground),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(fontSize: 10, color: Color(0xFF786F68)),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

class _SummaryColors extends StatelessWidget {
  final DisenoPersonalizado diseno;
  const _SummaryColors({required this.diseno});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        const Icon(Icons.palette_outlined, size: 22),
        const SizedBox(height: 6),
        const Text(
          'Colores',
          style: TextStyle(fontSize: 10, color: Color(0xFF786F68)),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children:
              [diseno.colorPrincipal, diseno.colorMangas, diseno.colorCuello]
                  .toSet()
                  .take(3)
                  .map(
                    (color) => Container(
                      width: 13,
                      height: 13,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: SoraColors.cardBorder),
                      ),
                    ),
                  )
                  .toList(),
        ),
      ],
    ),
  );
}

class _TallerChip extends StatelessWidget {
  final String nombre;
  const _TallerChip({required this.nombre});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: SoraColors.secondary.withValues(alpha: .3),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(Icons.storefront_outlined, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Cotizando con: $nombre',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
