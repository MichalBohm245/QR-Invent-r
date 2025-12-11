import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_sorter/models/item.dart';
import 'package:qr_sorter/services/db_service.dart';
import 'package:qr_sorter/widgets/qr_display.dart';
import 'package:qr_sorter/utils/qr_payload.dart';

class AddItemPage extends StatefulWidget {
  final Map<String, String>? initialData;

  const AddItemPage({super.key, this.initialData});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _qrDataCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _inventoryCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  DateTime? _dateOfPurchase;
  AssetStatus _status = AssetStatus.vacant;

  @override
  void initState() {
    super.initState();

  
    final generated = 'INV-${DateTime.now().millisecondsSinceEpoch}';


    final init = widget.initialData;
    if (init != null) {
      _titleCtrl.text = init['Názov'] ?? '';
      _descriptionCtrl.text = init['popis'] ?? '';
      _qrDataCtrl.text = init['qrData'] ?? '';
      _categoryCtrl.text = init['Kategória'] ?? '';
      _inventoryCtrl.text =
          init['inventárne číslo']?.isNotEmpty == true ? init['inventárne číslo']! : generated;
      _priceCtrl.text = init['cena'] ?? '';
      _locationCtrl.text = init['Umiestnenie'] ?? '';
      _noteCtrl.text = init['poznámka'] ?? '';

      final dRaw = init['dátum nákupu'] ?? init['dateOfPurchase'];
      if (dRaw != null && dRaw.isNotEmpty) {
        try {
          _dateOfPurchase = DateTime.parse(dRaw);
        } catch (_) {
          _dateOfPurchase = null;
        }
      }


      final statusRaw = init['stav'] ?? init['status'];
      if (statusRaw != null && statusRaw.isNotEmpty) {
        final idx = int.tryParse(statusRaw);
        if (idx != null && idx >= 0 && idx < AssetStatus.values.length) {
          _status = AssetStatus.values[idx];
        }
      }


      final qrRaw = init['qrData'];
      if (qrRaw != null && qrRaw.isNotEmpty) {
        try {
          final decoded = jsonDecode(qrRaw);
          if (decoded is Map<String, dynamic>) {

            _titleCtrl.text = _titleCtrl.text.isNotEmpty
                ? _titleCtrl.text
                : (decoded['title']?.toString() ?? decoded['Názov']?.toString() ?? '');
            _descriptionCtrl.text = _descriptionCtrl.text.isNotEmpty
                ? _descriptionCtrl.text
                : (decoded['description']?.toString() ?? decoded['popis']?.toString() ?? '');
            _categoryCtrl.text = _categoryCtrl.text.isNotEmpty
                ? _categoryCtrl.text
                : (decoded['category']?.toString() ?? decoded['Kategória']?.toString() ?? '');
            _inventoryCtrl.text = _inventoryCtrl.text.isNotEmpty
                ? _inventoryCtrl.text
                : (decoded['inventoryNumber']?.toString() ??
                    decoded['inventárne číslo']?.toString() ??
                    decoded['inventory_no']?.toString() ??
                    '');

            if (_priceCtrl.text.isEmpty && decoded['price'] != null) {
              _priceCtrl.text = decoded['price'].toString();
            }
            if (_locationCtrl.text.isEmpty &&
                (decoded['location'] ?? decoded['Umiestnenie']) != null) {
              _locationCtrl.text = (decoded['location'] ?? decoded['Umiestnenie']).toString();
            }
            if (_noteCtrl.text.isEmpty &&
                (decoded['note'] ?? decoded['poznámka']) != null) {
              _noteCtrl.text = (decoded['note'] ?? decoded['poznámka']).toString();
            }


            final dateRaw = decoded['dateOfPurchase'] ?? decoded['dátum nákupu'];
            if (_dateOfPurchase == null && dateRaw != null && dateRaw.toString().isNotEmpty) {
              try {
                _dateOfPurchase = DateTime.parse(dateRaw.toString());
              } catch (_) {

              }
            }


            final statusRaw2 = decoded['status'] ?? decoded['stav'];
            if (statusRaw2 != null && statusRaw2.toString().isNotEmpty) {
              final idx2 = int.tryParse(statusRaw2.toString());
              if (idx2 != null && idx2 >= 0 && idx2 < AssetStatus.values.length) {
                _status = AssetStatus.values[idx2];
              }
            }
          }
        } catch (_) {
        }
      }
    } else {
      _inventoryCtrl.text = generated;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _qrDataCtrl.dispose();
    _categoryCtrl.dispose();
    _inventoryCtrl.dispose();
    _priceCtrl.dispose();
    _locationCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfPurchase ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      setState(() {
        _dateOfPurchase = picked;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final id = (widget.initialData != null && (widget.initialData!['id']?.isNotEmpty == true))
        ? widget.initialData!['id']!
        : DateTime.now().microsecondsSinceEpoch.toString();

    final title = _titleCtrl.text.trim();
    final description = _descriptionCtrl.text.trim();
    final category = _categoryCtrl.text.trim();
    final inventoryNumber = _inventoryCtrl.text.trim();
    final price =
        _priceCtrl.text.isEmpty ? null : double.tryParse(_priceCtrl.text);
    final location = _locationCtrl.text.trim();
    final note = _noteCtrl.text.trim();

    final tempItem = Item(
      id: id,
      title: title,
      description: description,
      qrData: '',
      category: category,
      sorted: false,
      createdAt: DateTime.now(),
      inventoryNumber: inventoryNumber,
      dateOfPurchase: _dateOfPurchase,
      price: price,
      location: location,
      status: _status,
      note: note,
      iconCodePoint: 0,
      iconFontFamily: null,
    );

    final canonicalQrPayload = itemToQrPayload(tempItem);
    _qrDataCtrl.text = canonicalQrPayload;
    final item = tempItem.copyWith(qrData: canonicalQrPayload);

    try {
      await DBService().addItem(item);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Uložené')));
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      debugPrint('Uloženie zlyhalo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Uloženie zlyhalo: $e')));
      }
    }
  }

  String _formatDate(DateTime? d) {
    if (d == null) return 'Nenastavné';
    return DateFormat.yMMMd().format(d);
  }

  String _assetStatusLabel(AssetStatus s) {
    switch (s) {
      case AssetStatus.available:
        return 'Dostupné';
      case AssetStatus.reserved:
        return 'Rezervované';
      case AssetStatus.inService:
        return 'V používaní';
      case AssetStatus.broken:
        return 'V oprave';
      case AssetStatus.vacant:
        return 'Voľné';
      case AssetStatus.loaned:
        return 'Vypožičané';
      case AssetStatus.damaged:
        return 'Poškodené';
      case AssetStatus.writtenOff:
        return 'Odpísané';
      default:
        return s.toString().split('.').last;
    }
  }

  Item _previewItemFromForm() {
    final price = _priceCtrl.text.isEmpty ? null : double.tryParse(_priceCtrl.text);
    return Item(
      id: 'Zobrazenie',
      title: _titleCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      qrData: _qrDataCtrl.text.trim(),
      category: _categoryCtrl.text.trim(),
      sorted: false,
      createdAt: DateTime.now(),
      inventoryNumber: _inventoryCtrl.text.trim(),
      dateOfPurchase: _dateOfPurchase,
      price: price,
      location: _locationCtrl.text.trim(),
      status: _status,
      note: _noteCtrl.text.trim(),
      iconCodePoint: 0,
      iconFontFamily: null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewItem = _previewItemFromForm();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pridať'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('QR zobrazenie', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 160,
                      height: 160,
                      child: Center(
                        child: QrDisplay(
                          data: itemToQrPayload(previewItem),
                          size: 140,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Názov', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Prosím vložte názov' : null,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionCtrl,
                decoration: const InputDecoration(labelText: 'Popis', border: OutlineInputBorder()),
                minLines: 1,
                maxLines: 4,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _qrDataCtrl,
                decoration: const InputDecoration(labelText: 'QR data', border: OutlineInputBorder()),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(labelText: 'Kategória', border: OutlineInputBorder()),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _inventoryCtrl,
                decoration: const InputDecoration(labelText: 'Inventárne číslo', border: OutlineInputBorder()),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Dátum nákupu', border: OutlineInputBorder()),
                      child: Row(
                        children: [
                          Expanded(child: Text(_formatDate(_dateOfPurchase))),
                          TextButton(onPressed: _pickDate, child: const Text('Zvoľte')),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: 'Cena', prefixText: '\€', border: OutlineInputBorder()),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.isEmpty) return null;
                  return double.tryParse(v) == null ? 'Vložený údaj je nesprávny' : null;
                },
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationCtrl,
                decoration: const InputDecoration(labelText: 'Oddelenie / Miestnosť / Zodpovedný', border: OutlineInputBorder()),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<AssetStatus>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Stav predmetu', border: OutlineInputBorder()),
                items: AssetStatus.values.map((s) {
                  final text = _assetStatusLabel(s);
                  return DropdownMenuItem(value: s, child: Text(text));
                }).toList(),
                onChanged: (v) => setState(() => _status = v ?? AssetStatus.available),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(labelText: 'Poznámka / Výrobca / Typ', border: OutlineInputBorder()),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(icon: const Icon(Icons.save), label: const Text('Uložiť'), onPressed: _save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}