import 'package:cross_file/cross_file.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/photo_picker.dart';
import '../../models/furniture_item.dart';
import '../../viewmodels/room_detail_viewmodel.dart';

/// Formulaire d'ajout ou de modification d'un meuble.
class ItemFormScreen extends StatefulWidget {
  final FurnitureItem? item;
  const ItemFormScreen({super.key, this.item});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _price = TextEditingController(text: widget.item?.price.toStringAsFixed(0));
  late final _width = TextEditingController(text: _dim(widget.item?.widthCm));
  late final _depth = TextEditingController(text: _dim(widget.item?.depthCm));
  late final _height = TextEditingController(text: _dim(widget.item?.heightCm));
  late final _color = TextEditingController(text: widget.item?.color);
  late String _category = widget.item?.category ?? kFurnitureCategories.first;
  late ItemStatus _status = widget.item?.status ?? ItemStatus.wishlist;
  XFile? _photo;

  bool get _isEdit => widget.item != null;

  static String? _dim(double? v) => (v == null || v == 0) ? null : v.toStringAsFixed(0);

  @override
  void dispose() {
    for (final c in [_name, _price, _width, _depth, _height, _color]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.')) ?? 0;

  String? _optionalDim(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return Validators.positiveNumber(v, field: 'La dimension', max: 1000);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<RoomDetailViewModel>();
    final draft = FurnitureItem(
      id: widget.item?.id ?? '',
      roomId: vm.roomId,
      name: _name.text.trim(),
      category: _category,
      price: _num(_price),
      widthCm: _num(_width),
      depthCm: _num(_depth),
      heightCm: _num(_height),
      color: _color.text.trim(),
      status: _status,
      photoUrl: widget.item?.photoUrl,
      catalogId: widget.item?.catalogId,
      model3dUrl: widget.item?.model3dUrl,
      createdAt: widget.item?.createdAt ?? DateTime.now(),
    );
    final ok = await vm.saveItem(existing: widget.item, draft: draft, photo: _photo);
    if (!mounted) return;
    if (ok) {
      showAppSnack(context, _isEdit ? 'Meuble modifié.' : 'Meuble ajouté.');
      Navigator.pop(context);
    } else {
      showAppSnack(context, vm.errorMessage!, error: true);
    }
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(
      context,
      title: 'Supprimer ce meuble ?',
      message: '« ${widget.item!.name} » sera supprimé.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final vm = context.read<RoomDetailViewModel>();
    final done = await vm.deleteItem(widget.item!.id);
    if (!mounted) return;
    showAppSnack(context, done ? 'Meuble supprimé.' : vm.errorMessage!, error: !done);
    if (done) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<RoomDetailViewModel>().isLoading;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Modifier le meuble' : 'Nouveau meuble'),
        actions: [
          if (_isEdit) IconButton(tooltip: 'Supprimer', icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Hero(
              tag: 'item-${widget.item?.id ?? 'new'}',
              child: Material(
                color: Colors.transparent,
                child: PhotoPickerBox(
                  file: _photo,
                  url: widget.item?.photoUrl,
                  onPicked: (f) => setState(() => _photo = f),
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _name,
              label: 'Nom du meuble',
              icon: Icons.chair_outlined,
              validator: Validators.name,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: kFurnitureCategories.contains(_category) ? _category : 'Autre',
              decoration: const InputDecoration(labelText: 'Catégorie', prefixIcon: Icon(Icons.category_outlined)),
              items: kFurnitureCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _price,
              label: 'Prix',
              icon: Icons.sell_outlined,
              suffixText: 'DT',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) => Validators.positiveNumber(v, field: 'Le prix'),
            ),
            const SizedBox(height: 14),
            Text('Dimensions (optionnel)', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final (c, l) in [(_width, 'L'), (_depth, 'P'), (_height, 'H')]) ...[
                  Expanded(
                    child: AppTextField(
                      controller: c,
                      label: l,
                      suffixText: 'cm',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: _optionalDim,
                    ),
                  ),
                  if (l != 'H') const SizedBox(width: 10),
                ],
              ],
            ),
            const SizedBox(height: 14),
            AppTextField(controller: _color, label: 'Couleur / matière', icon: Icons.palette_outlined),
            const SizedBox(height: 18),
            Text('Statut', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<ItemStatus>(
              segments: ItemStatus.values
                  .map(
                    (s) => ButtonSegment(
                      value: s,
                      label: Text(s.label, style: const TextStyle(fontSize: 12)),
                    ),
                  )
                  .toList(),
              selected: {_status},
              onSelectionChanged: (s) => setState(() => _status = s.first),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: _isEdit ? 'Enregistrer' : 'Ajouter le meuble',
              icon: Icons.check,
              loading: loading,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
