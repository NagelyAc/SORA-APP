import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sora_app/core/routes/sora_router.dart';
import 'package:sora_app/core/theme/sora_colors.dart';
import 'package:sora_app/features/disenador/disenador_provider.dart';
import 'package:sora_app/features/disenador/pasos/paso1_prenda.dart';
import 'package:sora_app/features/disenador/pasos/paso2_colores.dart';
import 'package:sora_app/features/disenador/pasos/paso3_panel.dart';
import 'package:sora_app/features/disenador/pasos/paso4_logos.dart';
import 'package:sora_app/features/disenador/pasos/paso5_tela.dart';
import 'package:sora_app/features/disenador/pasos/paso6_detalles.dart';
import 'package:sora_app/features/disenador/widgets/preview_prenda.dart';
import 'package:sora_app/models/diseno_personalizado.dart';

/// Configurador inmersivo: la prenda ocupa la pantalla y los controles viven
/// en una bandeja inferior desplegable.
class DisenadorScreen extends StatefulWidget {
  const DisenadorScreen({super.key});

  @override
  State<DisenadorScreen> createState() => _DisenadorScreenState();
}

class _DisenadorScreenState extends State<DisenadorScreen> {
  bool _panelAbierto = true;

  static const _pasos = <_PasoInfo>[
    _PasoInfo(0, 'Prenda', Icons.checkroom_outlined),
    _PasoInfo(1, 'Color principal', Icons.palette_outlined),
    _PasoInfo(4, 'Material', Icons.texture_rounded),
    _PasoInfo(5, 'Detalles', Icons.tune_rounded),
    _PasoInfo(3, 'Bordado y logo', Icons.auto_awesome_outlined),
    _PasoInfo(2, 'Corte', Icons.content_cut_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<DisenadorProvider>(
      builder: (context, provider, _) {
        final paso = provider.pasoActual;
        return Scaffold(
          backgroundColor: SoraColors.background,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // ...
                final panelHeight = _panelAbierto
                    ? (constraints.maxHeight * .60)
                          .clamp(350.0, 520.0)
                          .toDouble()
                    : 120.0;
                return Column(
                  children: [
                    _TopBar(
                      title: _tituloPaso(paso, provider.diseno.prenda),
                      onBack: paso > 0 ? provider.retrocederPaso : null,
                      onReset: provider.reiniciar,
                    ),
                    if (provider.tieneTallerPreseleccionado)
                      _TallerSeleccionado(
                        nombre: provider.tallerPreseleccionado!.nombre,
                        onClear: provider.limpiarTallerPreseleccionado,
                      ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                        child: PreviewPrenda(diseno: provider.diseno),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOutCubic,
                      height: panelHeight,
                      child: _BottomCustomizer(
                        expanded: _panelAbierto,
                        currentStep: paso,
                        steps: _pasos,
                        design: provider.diseno,
                        onToggle: () =>
                            setState(() => _panelAbierto = !_panelAbierto),
                        onStep: (value) {
                          provider.irAPaso(value);
                          if (!_panelAbierto)
                            setState(() => _panelAbierto = true);
                        },
                        content: _buildPaso(paso),
                        onContinue: () {
                          if (paso == DisenadorProvider.totalPasos - 1) {
                            context.push(SoraRoutes.disenoListo);
                          } else {
                            provider.avanzarPaso();
                          }
                        },
                        isLastStep: paso == DisenadorProvider.totalPasos - 1,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaso(int paso) => switch (paso) {
    0 => const Paso1Prenda(key: ValueKey('paso1')),
    1 => const Paso2Colores(key: ValueKey('paso2')),
    2 => const Paso3Panel(key: ValueKey('paso3')),
    3 => const Paso4Logos(key: ValueKey('paso4')),
    4 => const Paso5Tela(key: ValueKey('paso5')),
    _ => const Paso6Detalles(key: ValueKey('paso6')),
  };

  String _tituloPaso(int paso, TipoPrenda prenda) {
    if (paso == 2) {
      return switch (prenda.categoria) {
        CategoriaPrenda.vestido => 'Corte y silueta',
        CategoriaPrenda.inferior => 'Largo y cintura',
        _ => 'Cortes y diseño',
      };
    }
    return _pasos.firstWhere((item) => item.step == paso).label;
  }
}

class _TopBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final VoidCallback onReset;
  const _TopBar({
    required this.title,
    required this.onBack,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF161819),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          _RoundAction(icon: onBack == null ? Icons.close_rounded : Icons.arrow_back_rounded, onTap: onBack ?? () => context.pop(), dark: true),
          const Spacer(),
          Text(title.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 1.5)),
          const Spacer(),
          _RoundAction(icon: Icons.refresh_rounded, onTap: onReset, dark: true),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool dark;
  const _RoundAction({
    required this.icon,
    required this.onTap,
    this.dark = false,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: dark ? SoraColors.onBackground : SoraColors.surface,
    shape: const CircleBorder(),
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(
          icon,
          color: dark ? Colors.white : SoraColors.onBackground,
          size: 20,
        ),
      ),
    ),
  );
}

class _TallerSeleccionado extends StatelessWidget {
  final String nombre;
  final VoidCallback onClear;
  const _TallerSeleccionado({required this.nombre, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: SoraColors.secondary.withValues(alpha: .35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.storefront_outlined, size: 17),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              'Cotizando con: $nombre',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: 'Quitar taller',
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded, size: 18),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _BottomCustomizer extends StatelessWidget {
  final bool expanded;
  final int currentStep;
  final List<_PasoInfo> steps;
  final DisenoPersonalizado design;
  final VoidCallback onToggle;
  final ValueChanged<int> onStep;
  final Widget content;
  final VoidCallback onContinue;
  final bool isLastStep;
  const _BottomCustomizer({
    required this.expanded,
    required this.currentStep,
    required this.steps,
    required this.design,
    required this.onToggle,
    required this.onStep,
    required this.content,
    required this.onContinue,
    required this.isLastStep,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SoraColors.background,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      elevation: 20,
      shadowColor: Colors.black26,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: SoraColors.onBackground.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Personalizar prenda',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const Divider(height: 1),
            SizedBox(
              height: 54,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                scrollDirection: Axis.horizontal,
                itemCount: steps.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final step = steps[index];
                  final selected = step.step == currentStep;
                  return ChoiceChip(
                    selected: selected,
                    onSelected: (_) => onStep(step.step),
                    avatar: Icon(step.icon, size: 16, color: selected ? Colors.white : SoraColors.onBackground),
                    label: Text(step.label),
                    labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: selected ? Colors.white : SoraColors.onBackground),
                    selectedColor: SoraColors.primary,
                    backgroundColor: SoraColors.surface,
                    side: BorderSide(color: selected ? SoraColors.primary : SoraColors.cardBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  );
                },
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: content,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: onContinue,
                      style: FilledButton.styleFrom(
                        backgroundColor: SoraColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isLastStep ? 'Guardar diseño' : 'Siguiente paso',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: SoraColors.onBackground.withValues(alpha: 0.1),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.favorite_border, size: 24),
                  ),
                ],
              ),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: SoraColors.onBackground,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Arrastra para explorar',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PasoInfo {
  final int step;
  final String label;
  final IconData icon;
  const _PasoInfo(this.step, this.label, this.icon);
}
