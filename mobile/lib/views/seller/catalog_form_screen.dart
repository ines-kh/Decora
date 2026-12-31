import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/photo_picker.dart';
import '../../models/catalog_item.dart';
import '../../repositories/interfaces/catalog_admin_repository.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/seller_viewmodel.dart';

const kCatalogStyles = [
  'Moderne',
  'Scandinave',
  'Industriel',
  'Classique',
  'Bohème',
  'Minimaliste',
  'Glamour',
  'Naturel',
  'Vintage',
];

/// Ajout ou modification d'un meuble du catalogue (réservé au vendeur).
class CatalogFormScreen extends StatefulWidget {
  final CatalogItem? item;
  const CatalogFormScreen({super.key, this.item});

  @override
  State<CatalogFormScreen> createState() => _CatalogFormScreenState();
}

class _CatalogFormScreenState extends State<CatalogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _description = TextEditingController(text: widget.item?.description);
  late final _price = TextEditingController(text: widget.item == null ? '' : '${widget.item!.price}');
  late final _width = TextEditingController(text: widget.item == null ? '' : '${widget.item!.widthCm}');
  late final _depth = TextEditingController(text: widget.item == null ? '' : '${widget.item!.depthCm}');
  late final _height = TextEditingController(text: widget.item == null ? '' : '${widget.item!.heightCm}');
  late final _stock = TextEditingController(text: widget.item == null ? '' : '${widget.item!.stock}');
  late int? _categoryId = widget.item?.categoryId;
  late String _style = kCatalogStyles.contains(widget.item?.style) ? widget.item!.style : kCatalogStyles.first;
  XFile? _photo;

  bool get _editing => widget.item != null;

  @override
  void dispose() {
    for (final c in [_name, _description, _price, _width, _depth, _height, _stock]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _intValidator(String? v, {required String field, int min = 1, int max = 100000}) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null) return '$field doit être un nombre entier.';
    if (n < min) return '$field doit être d\'au moins $min.';
    if (n > max) return '$field est trop grand (max $max).';
    return null;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      showAppSnack(context, 'Choisis une catégorie.', error: true);
      return;
    }
    final seller = context.read<SellerCatalogViewModel>();
    final draft = CatalogDraft(
      categoryId: _categoryId!,
      name: _name.text.trim(),
      description: _description.text.trim(),
      price: double.parse(_price.text.trim().replaceAll(',', '.')),
      widthCm: int.parse(_width.text.trim()),
      depthCm: int.parse(_depth.text.trim()),
      heightCm: int.parse(_height.text.trim()),
      style: _style,
      imageUrl: widget.item?.imageUrl,
      stock: int.parse(_stock.text.trim()),
    );
    final ok = _editing
        ? await seller.update(widget.item!.id, draft, photo: _photo)
        : await seller.create(draft, photo: _photo);
    if (!mounted) return;
    if (ok) {
      showAppSnack(context, _editing ? 'Meuble modifié.' : 'Meuble ajouté au catalogue.');
      Navigator.of(context).pop();
    } else {
      showAppSnack(context, seller.errorMessage ?? 'Enregistrement impossible.', error: true);
    }
  }

  Future<void> _delete() async {
    final seller = context.read<SellerCatalogViewModel>();
    final ok = await confirmDialog(
      context,
      title: 'Supprimer ce meuble ?',
      message: 'Il disparaîtra du catalogue des clients.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final done = await seller.delete(widget.item!.id);
    if (!mounted) return;
    if (done) {
      showAppSnack(context, 'Meuble supprimé.');
      Navigator.of(context).pop();
    } else {
      showAppSnack(context, seller.errorMessage ?? 'Suppression impossible.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<SellerCatalogViewModel>().isLoading;
    final categories = context.watch<CatalogViewModel>().categories;
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Modifier le meuble' : 'Nouveau meuble'),
        actions: [
          if (_editing) IconButton(tooltip: 'Supprimer', onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PhotoPickerBox(file: _photo, url: widget.item?.imageUrl, onPicked: (f) => setState(() => _photo = f)),
              const SizedBox(height: 18),
              AppTextField(
                controller: _name,
                label: 'Nom du meuble',
                icon: Icons.chair_outlined,
                validator: (v) => Validators.required(v, field: 'Le nom'),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<int>(
                initialValue: categories.any((c) => c.id == _categoryId) ? _categoryId : null,
                decoration: const InputDecoration(labelText: 'Catégorie', prefixIcon: Icon(Icons.category_outlined)),
                items: [
                  for (final c in categories)
                    DropdownMenuItem(value: c.id, child: Text('${c.icon ?? ''} ${c.name}'.trim())),
                ],
                onChanged: (v) => setState(() => _categoryId = v),
                validator: (v) => v == null ? 'Choisis une catégorie.' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _style,
                decoration: const InputDecoration(labelText: 'Style', prefixIcon: Icon(Icons.palette_outlined)),
                items: [for (final s in kCatalogStyles) DropdownMenuItem(value: s, child: Text(s))],
                onChanged: (v) => setState(() => _style = v ?? _style),
              ),
              const SizedBox(height: 14),
              AppTextField(controller: _description, label: 'Description', icon: Icons.notes, maxLines: 3),
              const SizedBox(height: 14),
              AppTextField(
                controller: _price,
                label: 'Prix de vente',
                icon: Icons.sell_outlined,
                suffixText: 'DT',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => Validators.positiveNumber(v, field: 'Le prix', max: 1000000),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _width,
                      label: 'Largeur',
                      suffixText: 'cm',
                      keyboardType: TextInputType.number,
                      validator: (v) => _intValidator(v, field: 'La largeur', max: 1000),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppTextField(
                      controller: _depth,
                      label: 'Profondeur',
                      suffixText: 'cm',
                      keyboardType: TextInputType.number,
                      validator: (v) => _intValidator(v, field: 'La profondeur', max: 1000),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppTextField(
                      controller: _height,
                      label: 'Hauteur',
                      suffixText: 'cm',
                      keyboardType: TextInputType.number,
                      validator: (v) => _intValidator(v, field: 'La hauteur', max: 1000),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _stock,
                label: 'Exemplaires en stock',
                icon: Icons.inventory_2_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                validator: (v) => _intValidator(v, field: 'Le stock', min: 0, max: 100000),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: _editing ? 'Enregistrer' : 'Ajouter au catalogue',
                loading: loading,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
