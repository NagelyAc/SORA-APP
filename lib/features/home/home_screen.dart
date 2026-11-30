import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sora_app/core/routes/sora_router.dart';
import 'package:sora_app/core/theme/sora_colors.dart';
import 'package:sora_app/features/disenador/disenador_provider.dart';
import 'package:sora_app/models/diseno_personalizado.dart';

/// Portada de SORA con renders del catálogo que coinciden con el visor 3D.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _prendas = <_PrendaCatalogo>[
    _PrendaCatalogo(TipoPrenda.casaca, 'Casacas', 'casaca', 'Modelos urbanos'),
    _PrendaCatalogo(TipoPrenda.polera, 'Hoodies', 'hoodie', 'Con capucha'),
    _PrendaCatalogo(TipoPrenda.polo, 'Polos', 'polo', 'Clásicos'),
    _PrendaCatalogo(TipoPrenda.camisa, 'Camisas', 'camisa', 'A medida'),
    _PrendaCatalogo(TipoPrenda.pantalon, 'Pantalones', 'pantalon', 'Corte recto'),
    _PrendaCatalogo(TipoPrenda.short, 'Shorts', 'short', 'Casuales'),
    _PrendaCatalogo(TipoPrenda.falda, 'Faldas', 'falda', 'Diseños fluidos'),
    _PrendaCatalogo(TipoPrenda.vestido, 'Vestidos', 'vestido', 'Especiales'),
  ];

  void _abrirDisenador(BuildContext context, [TipoPrenda? prenda]) {
    if (prenda != null) {
      final provider = context.read<DisenadorProvider>();
      provider.reiniciar();
      provider.actualizarDiseno(provider.diseno.copyWith(prenda: prenda));
    }
    context.go(SoraRoutes.disenador);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: SoraColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SORA',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: SoraColors.primary,
                        fontFamily: 'serif',
                        letterSpacing: 4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: () => context.go(SoraRoutes.perfil),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: const BoxDecoration(
                          color: SoraColors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person_outline_rounded, color: SoraColors.onBackground, size: 25),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverToBoxAdapter(child: _Hero(onDesign: () => _abrirDisenador(context))),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 34, 24, 14),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Prendas para diseñar', style: theme.textTheme.titleLarge),
                    TextButton(onPressed: () => _abrirDisenador(context), child: const Text('Ver todas')),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _PrendaCard(
                    item: _prendas[index],
                    onTap: () => _abrirDisenador(context, _prendas[index].tipo),
                  ),
                  childCount: _prendas.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: .69,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final VoidCallback onDesign;
  const _Hero({required this.onDesign});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      height: 356,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: const Color(0xFFF0E8DF), borderRadius: BorderRadius.circular(28)),
      child: Stack(
        children: [
          Positioned(
            right: -46,
            bottom: -18,
            top: 34,
            width: 220,
            child: Image.asset('assets/catalog/casaca.png', fit: BoxFit.contain),
          ),
          Positioned(
            left: 22,
            top: 30,
            width: 210,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Diseña prendas\na tu manera.',
                  style: text.displaySmall?.copyWith(
                    fontFamily: 'serif', fontWeight: FontWeight.w600, height: .98, color: SoraColors.onBackground,
                  ),
                ),
                const SizedBox(height: 16),
                const SizedBox(
                  width: 162,
                  child: Text('Tu estilo, tus ideas, nuestras creaciones.', style: TextStyle(color: Color(0xFF756961), fontSize: 14, height: 1.45)),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: onDesign,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Comenzar a diseñar'),
                  style: FilledButton.styleFrom(
                    backgroundColor: SoraColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => context.go(SoraRoutes.talleres),
                  icon: const Icon(Icons.storefront_outlined, size: 18),
                  label: const Text('Explorar talleres'),
                  style: TextButton.styleFrom(foregroundColor: SoraColors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrendaCard extends StatelessWidget {
  final _PrendaCatalogo item;
  final VoidCallback onTap;
  const _PrendaCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SoraColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
          child: Column(
            children: [
              Expanded(
                child: Image.asset(
                  'assets/catalog/${item.imagen}.png',
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
              const SizedBox(height: 8),
              Text(item.nombre, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(item.descripcion, style: const TextStyle(fontSize: 11, color: Color(0xFF7B7067))),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrendaCatalogo {
  final TipoPrenda tipo;
  final String nombre;
  final String imagen;
  final String descripcion;
  const _PrendaCatalogo(this.tipo, this.nombre, this.imagen, this.descripcion);
}
