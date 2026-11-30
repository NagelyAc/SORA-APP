import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sora_app/core/theme/sora_colors.dart';
import 'package:sora_app/models/diseno_personalizado.dart';
import 'package:sora_app/features/disenador/disenador_provider.dart';

/// Paso 2: Paleta de colores
class Paso2Colores extends StatefulWidget {
  const Paso2Colores({super.key});

  @override
  State<Paso2Colores> createState() => _Paso2ColoresState();
}

class _Paso2ColoresState extends State<Paso2Colores> {
  int _tabActiva = 0;

  List<_ColorPart> _partsFor(TipoPrenda prenda) => switch (prenda) {
    TipoPrenda.polo => const [
      _ColorPart('Cuerpo', 0),
      _ColorPart('Mangas', 2),
      _ColorPart('Cuello', 3),
    ],
    TipoPrenda.casaca => const [
      _ColorPart('Cuerpo', 0),
      _ColorPart('Mangas', 2),
      _ColorPart('Ribetes', 3),
    ],
    TipoPrenda.polera => const [
      _ColorPart('Cuerpo', 0),
      _ColorPart('Mangas', 2),
      _ColorPart('Capucha', 3),
    ],
    _ => const [_ColorPart('Color principal', 0)],
  };

  Color _colorForSlot(DisenoPersonalizado d, int slot) {
    switch (slot) {
      case 0:
        return d.colorPrincipal;
      case 1:
        return d.colorAccento;
      case 2:
        return d.colorMangas;
      case 3:
        return d.colorCuello;
      default:
        return d.colorPrincipal;
    }
  }

  DisenoPersonalizado _applyColor(DisenoPersonalizado d, Color c, int slot) {
    switch (slot) {
      // Keep legacy panels monochrome too, since there is no longer a visible
      // accent setting for the user to manage.
      case 0:
        return d.copyWith(colorPrincipal: c, colorAccento: c);
      case 2:
        return d.copyWith(colorMangas: c);
      case 3:
        return d.copyWith(colorCuello: c);
      default:
        return d;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DisenadorProvider>();
    final diseno = provider.diseno;
    final parts = _partsFor(diseno.prenda);
    final activeIndex = _tabActiva.clamp(0, parts.length - 1);
    final activePart = parts[activeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ControlLabel(
          icon: Icons.checkroom,
          label: 'Prenda',
          sublabel: 'Tipo de prenda seleccionada',
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            diseno.prenda.label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 32),

        _ControlLabel(icon: Icons.palette_outlined, label: 'Color principal'),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _ColorDot(
                color: const Color(0xFFA8C7CE),
                selected: diseno.colorPrincipal == const Color(0xFFA8C7CE),
                onTap: () => provider.actualizarDiseno(
                  _applyColor(diseno, const Color(0xFFA8C7CE), activePart.slot),
                ),
              ),
              _ColorDot(
                color: Colors.white,
                selected: diseno.colorPrincipal == Colors.white,
                onTap: () => provider.actualizarDiseno(
                  _applyColor(diseno, Colors.white, activePart.slot),
                ),
              ),
              _ColorDot(
                color: const Color(0xFFE9DED2),
                selected: diseno.colorPrincipal == const Color(0xFFE9DED2),
                onTap: () => provider.actualizarDiseno(
                  _applyColor(diseno, const Color(0xFFE9DED2), activePart.slot),
                ),
              ),
              _ColorDot(
                color: const Color(0xFF8B8175),
                selected: diseno.colorPrincipal == const Color(0xFF8B8175),
                onTap: () => provider.actualizarDiseno(
                  _applyColor(diseno, const Color(0xFF8B8175), activePart.slot),
                ),
              ),
              _ColorDot(
                color: const Color(0xFF292522),
                selected: diseno.colorPrincipal == const Color(0xFF292522),
                onTap: () => provider.actualizarDiseno(
                  _applyColor(diseno, const Color(0xFF292522), activePart.slot),
                ),
              ),
              _ColorDot(
                color: SoraColors.primary,
                selected: diseno.colorPrincipal == SoraColors.primary,
                onTap: () => provider.actualizarDiseno(
                  _applyColor(diseno, SoraColors.primary, activePart.slot),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        _ControlLabel(icon: Icons.layers_outlined, label: 'Material'),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _MaterialDot(
                label: 'Lino',
                selected: diseno.tela == TipoTela.lino,
                onTap: () => provider.actualizarDiseno(
                  diseno.copyWith(tela: TipoTela.lino),
                ),
              ),
              _MaterialDot(
                label: 'Algodón',
                selected: diseno.tela == TipoTela.algodon,
                onTap: () => provider.actualizarDiseno(
                  diseno.copyWith(tela: TipoTela.algodon),
                ),
              ),
              _MaterialDot(
                label: 'Denim',
                selected: diseno.tela == TipoTela.denim,
                onTap: () => provider.actualizarDiseno(
                  diseno.copyWith(tela: TipoTela.denim),
                ),
              ),
              _MaterialDot(
                label: 'Taslan',
                selected: diseno.tela == TipoTela.taslan,
                onTap: () => provider.actualizarDiseno(
                  diseno.copyWith(tela: TipoTela.taslan),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        _ControlLabel(
          icon: Icons.tune,
          label: 'Detalles',
          sublabel: 'Cuello, puños y botones',
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _ColorDot(
                color: const Color(0xFF7A3E27),
                selected: false,
                onTap: () {},
              ),
              _ColorDot(
                color: const Color(0xFFE9DED2),
                selected: true,
                onTap: () {},
              ),
              _ColorDot(
                color: const Color(0xFF292522),
                selected: false,
                onTap: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        _ControlLabel(
          icon: Icons.auto_awesome_outlined,
          label: 'Bordado / Estampado',
          sublabel: 'Añade diseños únicos',
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              _SquareIconOption(icon: Icons.filter_vintage_outlined),
              _SquareIconOption(icon: Icons.sentiment_satisfied_alt_outlined),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'SORA',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              _SquareIconOption(icon: Icons.add),
            ],
          ),
        ),
        const SizedBox(height: 32),

        _ControlLabel(
          icon: Icons.branding_watermark_outlined,
          label: 'Logo',
          sublabel: 'Tu marca, tu identidad',
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              _SquareTextOption(text: 'S', selected: true),
              _SquareIconOption(icon: Icons.vignette_outlined),
              _SquareIconOption(icon: Icons.landscape_outlined),
              _SquareIconOption(icon: Icons.add),
            ],
          ),
        ),
        const SizedBox(height: 32),

        _ControlLabel(icon: Icons.straighten, label: 'Talla'),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              'XS',
              'S',
              'M',
              'L',
              'XL',
              'XXL',
            ].map((t) => _TallaOption(label: t, selected: t == 'M')).toList(),
          ),
        ),
      ],
    );
  }
}

class _SquareIconOption extends StatelessWidget {
  final IconData icon;
  const _SquareIconOption({required this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 20),
    );
  }
}

class _SquareTextOption extends StatelessWidget {
  final String text;
  final bool selected;
  const _SquareTextOption({required this.text, this.selected = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: selected ? SoraColors.onBackground : Colors.white,
        border: Border.all(
          color: selected ? SoraColors.onBackground : Colors.black12,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : SoraColors.onBackground,
          ),
        ),
      ),
    );
  }
}

class _TallaOption extends StatelessWidget {
  final String label;
  final bool selected;
  const _TallaOption({required this.label, this.selected = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      width: 48,
      height: 40,
      decoration: BoxDecoration(
        color: selected ? SoraColors.onBackground : Colors.white,
        border: Border.all(
          color: selected ? SoraColors.onBackground : Colors.black12,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : SoraColors.onBackground,
          ),
        ),
      ),
    );
  }
}

// Modelo para identificar las partes de la prenda
class _ColorPart {
  final String label;
  final int slot;

  const _ColorPart(this.label, this.slot);
}

// Título de cada sección
class _ControlLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? sublabel;

  const _ControlLabel({required this.icon, required this.label, this.sublabel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Icon(icon, color: SoraColors.primary, size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (sublabel != null)
                  Text(
                    sublabel!,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Selector de colores
class _ColorDot extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? SoraColors.primary : Colors.black12,
            width: selected ? 3 : 1,
          ),
        ),
        child: selected
            ? Icon(
                Icons.check,
                size: 18,
                color: color.computeLuminance() < 0.4
                    ? Colors.white
                    : Colors.black,
              )
            : null,
      ),
    );
  }
}

// Selector de materiales
class _MaterialDot extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MaterialDot({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? SoraColors.primary.withOpacity(0.12) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? SoraColors.primary : Colors.black12,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? SoraColors.primary : Colors.black87,
          ),
        ),
      ),
    );
  }
}
