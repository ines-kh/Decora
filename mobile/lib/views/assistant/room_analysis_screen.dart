import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/photo_picker.dart';
import '../../core/widgets/picked_image.dart';
import '../../models/catalog_item.dart';
import '../../models/room_analysis.dart';
import '../../repositories/interfaces/ai_repository.dart';
import '../../viewmodels/room_analysis_viewmodel.dart';

final _money = NumberFormat.decimalPattern('fr_FR');

/// L'utilisateur envoie une photo de sa pièce, l'assistant l'analyse.
class RoomAnalysisScreen extends StatelessWidget {
  const RoomAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(create: (_) => RoomAnalysisViewModel(locator<AiRepository>()), child: const _Body());
  }
}

class _Body extends StatefulWidget {
  const _Body();

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final vm = context.read<RoomAnalysisViewModel>();
    final file = await pickImage(context);
    if (file != null) vm.setPhoto(file);
  }

  Future<void> _analyze() async {
    final vm = context.read<RoomAnalysisViewModel>();
    FocusScope.of(context).unfocus();
    final ok = await vm.analyze(note: _note.text);
    if (!ok && mounted) showAppSnack(context, vm.errorMessage ?? 'Analyse impossible.', error: true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RoomAnalysisViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Analyser ma pièce')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Envoie une photo de ta pièce : je détecte le style, les couleurs et je te propose des meubles du catalogue.',
            style: TextStyle(color: Colors.grey.shade700, height: 1.4),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: vm.isLoading ? null : _pick,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                height: 220,
                color: AppColors.primary.withValues(alpha: 0.08),
                child: vm.photo == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined, size: 44, color: AppColors.primary),
                          SizedBox(height: 8),
                          Text(
                            'Ajouter une photo',
                            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                          ),
                        ],
                      )
                    : PickedImage(vm.photo!, fit: BoxFit.cover, width: double.infinity),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _note,
            maxLength: 300,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Précision (optionnel)',
              hintText: 'Ex : petite chambre, budget serré, j\'aime le bois clair',
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Analyser la pièce',
            icon: Icons.auto_awesome,
            loading: vm.isLoading,
            onPressed: vm.canAnalyze ? _analyze : null,
          ),
          if (vm.isLoading)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Column(
                children: [
                  const ShimmerBox(height: 90, radius: 16),
                  const SizedBox(height: 10),
                  const ShimmerBox(height: 140, radius: 16),
                  const SizedBox(height: 10),
                  Text(
                    'Analyse en cours, cela peut prendre quelques secondes…',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          if (vm.result != null) _Result(result: vm.result!),
        ],
      ),
    );
  }
}

Color? _parseColor(String hex) {
  final h = hex.replaceAll('#', '').trim();
  if (h.length != 6) return null;
  final v = int.tryParse(h, radix: 16);
  return v == null ? null : Color(0xFF000000 | v);
}

class _Result extends StatelessWidget {
  final RoomAnalysis result;
  const _Result({required this.result});

  @override
  Widget build(BuildContext context) {
    final colors = result.colors.map(_parseColor).whereType<Color>().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.roomType.isEmpty ? 'Ta pièce' : result.roomType,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (result.style.isNotEmpty)
                      Chip(avatar: const Icon(Icons.palette_outlined, size: 18), label: Text(result.style)),
                    if (result.mood.isNotEmpty)
                      Chip(avatar: const Icon(Icons.wb_twilight, size: 18), label: Text(result.mood)),
                  ],
                ),
                if (colors.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: colors
                        .map(
                          (c) => Container(
                            width: 34,
                            height: 34,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black12),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ).animate().fadeIn().slideY(begin: 0.1),
        _Section(
          title: 'Points forts',
          icon: Icons.thumb_up_alt_outlined,
          color: AppColors.success,
          lines: result.strengths,
        ),
        _Section(
          title: 'À améliorer',
          icon: Icons.build_outlined,
          color: AppColors.primary,
          lines: result.improvements,
        ),
        _Section(title: 'Conseils', icon: Icons.lightbulb_outline, color: AppColors.secondary, lines: result.tips),
        if (result.estimatedBudget > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Budget estimé : ${_money.format(result.estimatedBudget)} DT',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
        if (result.suggestions.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            'Meubles suggérés',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...result.suggestions.map((s) => _SuggestionTile(item: s)),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> lines;

  const _Section({required this.title, required this.icon, required this.color, required this.lines});

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 6),
          ...lines.map(
            (l) => Padding(
              padding: const EdgeInsets.only(left: 28, bottom: 4),
              child: Text('• $l', style: const TextStyle(height: 1.35)),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 150.ms);
  }
}

class _SuggestionTile extends StatelessWidget {
  final CatalogItem item;
  const _SuggestionTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: NetImage(item.imageUrl, width: 64, height: 64, fallbackIcon: Icons.chair_outlined),
        ),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          [
            '${_money.format(item.price)} DT',
            if (item.reason != null && item.reason!.isNotEmpty) item.reason!,
          ].join('\n'),
        ),
        isThreeLine: item.reason != null && item.reason!.isNotEmpty,
      ),
    );
  }
}
