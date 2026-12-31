import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/photo_picker.dart';
import '../../models/rental_item.dart';
import '../../viewmodels/seller_viewmodel.dart';

/// Ajout ou modification d'un décor à louer.
class RentalFormScreen extends StatefulWidget {
  final RentalItem? rental;
  const RentalFormScreen({super.key, this.rental});

  @override
  State<RentalFormScreen> createState() => _RentalFormScreenState();
}

class _RentalFormScreenState extends State<RentalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.rental?.name);
  late final _description = TextEditingController(text: widget.rental?.description);
  late final _price = TextEditingController(text: widget.rental == null ? '' : '${widget.rental!.pricePerDay}');
  late final _stock = TextEditingController(text: widget.rental == null ? '' : '${widget.rental!.totalStock}');
  late PartyType _party = widget.rental?.party ?? PartyType.mariage;
  XFile? _photo;

  bool get _editing => widget.rental != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  String? _stockValidator(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null) return 'Le stock doit être un nombre entier.';
    if (n < 1) return 'Le stock doit être d\'au moins 1.';
    if (n > 1000) return 'Le stock est trop grand (max 1000).';
    return widget.rental?.stockError(n);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<SellerViewModel>();
    final price = double.parse(_price.text.trim().replaceAll(',', '.'));
    final stock = int.parse(_stock.text.trim());
    final ok = _editing
        ? await vm.editRental(
            widget.rental!,
            name: _name.text,
            description: _description.text,
            party: _party,
            pricePerDay: price,
            stock: stock,
            photo: _photo,
          )
        : await vm.addRental(
            name: _name.text,
            description: _description.text,
            party: _party,
            pricePerDay: price,
            stock: stock,
            photo: _photo,
          );
    if (!mounted) return;
    if (ok) {
      showAppSnack(context, _editing ? 'Décor modifié.' : 'Décor ajouté à ton stock.');
      Navigator.of(context).pop();
    } else {
      showAppSnack(context, vm.errorMessage ?? 'Enregistrement impossible.', error: true);
    }
  }

  Future<void> _delete() async {
    final vm = context.read<SellerViewModel>();
    final ok = await confirmDialog(
      context,
      title: 'Supprimer ce décor ?',
      message: 'Il disparaîtra de la liste des clients.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final done = await vm.deleteRental(widget.rental!);
    if (!mounted) return;
    if (done) {
      showAppSnack(context, 'Décor supprimé.');
      Navigator.of(context).pop();
    } else {
      showAppSnack(context, vm.errorMessage ?? 'Suppression impossible.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<SellerViewModel>().isLoading;
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Modifier le décor' : 'Nouveau décor'),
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
              PhotoPickerBox(file: _photo, url: widget.rental?.imageUrl, onPicked: (f) => setState(() => _photo = f)),
              const SizedBox(height: 18),
              AppTextField(
                controller: _name,
                label: 'Nom du décor',
                icon: Icons.celebration_outlined,
                validator: (v) => Validators.required(v, field: 'Le nom'),
              ),
              const SizedBox(height: 14),
              Text('Pour quelle fête ?', style: TextStyle(color: Theme.of(context).hintColor)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final p in PartyType.values)
                    ChoiceChip(
                      label: Text('${p.emoji} ${p.label}'),
                      selected: _party == p,
                      onSelected: (_) => setState(() => _party = p),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(controller: _description, label: 'Description', icon: Icons.notes, maxLines: 3),
              const SizedBox(height: 14),
              AppTextField(
                controller: _price,
                label: 'Prix de location par jour',
                icon: Icons.sell_outlined,
                suffixText: 'DT',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => Validators.positiveNumber(v, field: 'Le prix', max: 100000),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _stock,
                label: 'Exemplaires en stock',
                icon: Icons.inventory_2_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                validator: _stockValidator,
              ),
              if (_editing) ...[
                const SizedBox(height: 8),
                Text(
                  '${widget.rental!.reserved} exemplaire(s) actuellement réservé(s).',
                  style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
                ),
              ],
              const SizedBox(height: 24),
              PrimaryButton(label: _editing ? 'Enregistrer' : 'Ajouter au stock', loading: loading, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
