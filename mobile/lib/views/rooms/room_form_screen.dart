import 'package:cross_file/cross_file.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/photo_picker.dart';
import '../../models/room.dart';
import '../../viewmodels/rooms_viewmodel.dart';
import 'room_preview.dart';
import 'room_type_tiles.dart';

const kRoomStyles = ['Moderne', 'Scandinave', 'Industriel', 'Bohème', 'Classique', 'Minimaliste'];

/// Formulaire d'ajout ou de modification d'une pièce.
class RoomFormScreen extends StatefulWidget {
  final Room? room;
  const RoomFormScreen({super.key, this.room});

  @override
  State<RoomFormScreen> createState() => _RoomFormScreenState();
}

class _RoomFormScreenState extends State<RoomFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.room?.name);
  late final _width = TextEditingController(text: _metersText(widget.room?.widthCm));
  late final _length = TextEditingController(text: _metersText(widget.room?.lengthCm));
  late final _budget = TextEditingController(text: widget.room?.budget.toStringAsFixed(0));
  late RoomType _type = widget.room?.type ?? RoomType.chambre;
  late String _style = widget.room?.style ?? kRoomStyles.first;
  XFile? _photo;

  bool get _isEdit => widget.room != null;

  @override
  void dispose() {
    _name.dispose();
    _width.dispose();
    _length.dispose();
    _budget.dispose();
    super.dispose();
  }

  double _num(TextEditingController c) => double.parse(c.text.trim().replaceAll(',', '.'));

  /// Les dimensions sont enregistrées en cm mais saisies en mètres.
  static String? _metersText(double? cm) {
    if (cm == null) return null;
    return (cm / 100).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '').replaceAll('.', ',');
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final draft = Room(
      id: widget.room?.id ?? '',
      name: _name.text.trim(),
      type: _type,
      widthCm: _num(_width) * 100,
      lengthCm: _num(_length) * 100,
      budget: _num(_budget),
      style: _style,
      photoUrl: widget.room?.photoUrl,
      wallColor: widget.room?.wallColor,
      floorColor: widget.room?.floorColor,
      createdAt: widget.room?.createdAt ?? now,
      updatedAt: now,
    );
    final vm = context.read<RoomsViewModel>();
    final ok = await vm.saveRoom(existing: widget.room, draft: draft, photo: _photo);
    if (!mounted) return;
    if (ok) {
      showAppSnack(context, _isEdit ? 'Pièce modifiée.' : 'Pièce ajoutée.');
      Navigator.pop(context);
    } else {
      showAppSnack(context, vm.errorMessage!, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<RoomsViewModel>().isLoading;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Modifier la pièce' : 'Nouvelle pièce')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ListenableBuilder(
              listenable: Listenable.merge([_width, _length]),
              builder: (context, _) => RoomPreview(widthText: _width.text, lengthText: _length.text),
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _name,
              label: 'Nom de la pièce',
              icon: Icons.label_outline,
              validator: Validators.name,
            ),
            const SizedBox(height: 14),
            Text('Type de pièce', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            RoomTypeTiles(selected: _type, onChanged: (v) => setState(() => _type = v)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _width,
                    label: 'Largeur',
                    suffixText: 'm',
                    hint: 'ex. 4,5',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) => Validators.roomDimensionMeters(v, field: 'La largeur'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: _length,
                    label: 'Longueur',
                    suffixText: 'm',
                    hint: 'ex. 3,8',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) => Validators.roomDimensionMeters(v, field: 'La longueur'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _budget,
              label: 'Budget',
              icon: Icons.account_balance_wallet_outlined,
              suffixText: 'DT',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) => Validators.positiveNumber(v, field: 'Le budget'),
            ),
            const SizedBox(height: 18),
            Text('Style', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kRoomStyles
                  .map(
                    (s) => ChoiceChip(
                      label: Text(s),
                      selected: _style == s,
                      onSelected: (_) => setState(() => _style = s),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
            Text('Photo (facultative)', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            PhotoPickerBox(file: _photo, url: widget.room?.photoUrl, onPicked: (f) => setState(() => _photo = f)),
            const SizedBox(height: 28),
            PrimaryButton(
              label: _isEdit ? 'Enregistrer' : 'Créer ma pièce',
              icon: Icons.arrow_forward,
              loading: loading,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
