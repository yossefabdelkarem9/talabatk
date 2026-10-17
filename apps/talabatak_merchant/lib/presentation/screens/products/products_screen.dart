import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../data/models/menu_item_model.dart';
import '../../providers/merchant_auth_provider.dart';

/// Product catalog backed by restaurants/{merchantId}/menu_items — the exact
/// collection the customer app streams, so saved items appear immediately.
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final merchantId = context.watch<MerchantAuthProvider>().merchantProfile?.id;
    if (merchantId == null) return const SizedBox();

    final menuRef = FirebaseFirestore.instance
        .collection('restaurants')
        .doc(merchantId)
        .collection('menu_items');

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: merchantId.isEmpty ? null : () => _showProductDialog(context, merchantId),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: menuRef.orderBy('sortOrder').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('No products. Add some!'));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final item = MenuItemModel.fromJson(
                docs[index].data() as Map<String, dynamic>,
                docs[index].id,
              );

              return ListTile(
                leading: item.imageUrl.isNotEmpty
                    ? Image.network(
                        item.imageUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(Icons.fastfood),
                      )
                    : const Icon(Icons.fastfood),
                title: Text(item.name),
                subtitle: Text(
                  '${item.price.toStringAsFixed(2)} EGP'
                  '${item.discountPrice != null ? ' → ${item.discountPrice!.toStringAsFixed(2)}' : ''}'
                  ' | ${item.isAvailable ? 'Available' : 'Hidden'}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: item.isAvailable,
                      onChanged: (val) =>
                          menuRef.doc(item.id).update({'isAvailable': val}),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () =>
                          _showProductDialog(context, merchantId, existing: item),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showProductDialog(
    BuildContext context,
    String merchantId, {
    MenuItemModel? existing,
  }) async {
    final result = await showDialog<(_MenuItemAction, MenuItemModel?)>(
      context: context,
      builder: (context) => _ProductDialog(merchantId: merchantId, existing: existing),
    );

    if (result == null) return;
    final (action, item) = result;
    final menuRef = FirebaseFirestore.instance
        .collection('restaurants')
        .doc(merchantId)
        .collection('menu_items');

    switch (action) {
      case _MenuItemAction.save:
        if (item == null) return;
        final docId = item.id.isEmpty ? menuRef.doc().id : item.id;
        await menuRef.doc(docId).set(item.toFirestore(), SetOptions(merge: true));
        break;
      case _MenuItemAction.delete:
        if (existing != null) await menuRef.doc(existing.id).delete();
        break;
    }
  }
}

enum _MenuItemAction { save, delete }

class _ProductDialog extends StatefulWidget {
  final String merchantId;
  final MenuItemModel? existing;

  const _ProductDialog({required this.merchantId, this.existing});

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _discount;
  late final TextEditingController _sortOrder;
  late final TextEditingController _description;

  String? _categoryId;
  String _imageUrl = '';
  bool _uploading = false;
  String? _error;
  QuerySnapshot<Map<String, dynamic>>? _categories;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _price = TextEditingController(text: e != null ? e.price.toString() : '');
    _discount =
        TextEditingController(text: e?.discountPrice?.toString() ?? '');
    _sortOrder = TextEditingController(text: e != null ? e.sortOrder.toString() : '0');
    _description = TextEditingController(text: e?.description ?? '');
    _imageUrl = e?.imageUrl ?? '';
    _categoryId = e?.categoryId.isEmpty == true ? null : e?.categoryId;
    FirebaseFirestore.instance
        .collection('categories')
        .orderBy('sortOrder')
        .get()
        .then((snap) {
      if (mounted) setState(() => _categories = snap);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _discount.dispose();
    _sortOrder.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickAndUpload() async {
    final uid = context.read<MerchantAuthProvider>().user!.uid;
    setState(() => _uploading = true);
    try {
      final picked = await ImagePicker()
          .pickImage(source: ImageSource.gallery, maxWidth: 900, imageQuality: 80);
      if (picked == null) {
        setState(() => _uploading = false);
        return;
      }

      final ref = FirebaseStorage.instance
          .ref('merchant_products/$uid')
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      final task = await ref.putData(
        await picked.readAsBytes(),
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await task.ref.getDownloadURL();
      setState(() {
        _imageUrl = url;
        _uploading = false;
      });
    } catch (e) {
      setState(() {
        _uploading = false;
        _error = 'Image upload failed: $e';
      });
    }
  }

  bool get _formValid =>
      _name.text.trim().isNotEmpty &&
      _categoryId != null &&
      (double.tryParse(_price.text) ?? -1) > 0;

  void _save() {
    if (!_formValid) {
      setState(() => _error = 'Name, category and a positive price are required.');
      return;
    }
    final price = double.parse(_price.text.trim());
    final discountRaw = double.tryParse(_discount.text.trim());
    final discount = (discountRaw != null && discountRaw > 0 && discountRaw < price)
        ? discountRaw
        : null;

    final item = MenuItemModel(
      id: widget.existing?.id ?? '',
      restaurantId: widget.merchantId,
      categoryId: _categoryId!,
      name: _name.text.trim(),
      description: _description.text.trim(),
      price: price,
      discountPrice: discount,
      imageUrl: _imageUrl,
      isAvailable: widget.existing?.isAvailable ?? true,
      sortOrder: int.tryParse(_sortOrder.text.trim()) ?? widget.existing?.sortOrder ?? 0,
    );
    Navigator.of(context).pop((_MenuItemAction.save, item));
  }

  @override
  Widget build(BuildContext context) {
    final categoryItems = (_categories?.docs ?? const <QueryDocumentSnapshot<Map<String, dynamic>>>[])
        .map((d) => DropdownMenuItem<String>(
              value: d.id,
              child: Text('${d['icon'] ?? ''} ${d['name'] ?? ''}'),
            ))
        .toList();

    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Product' : 'Edit Product'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_uploading)
              const Center(child: CircularProgressIndicator())
            else if (_imageUrl.isEmpty)
              TextButton.icon(
                icon: const Icon(Icons.photo_camera),
                label: const Text('Pick Image'),
                onPressed: _pickAndUpload,
              )
            else
              Row(
                children: [
                  Image.network(
                    _imageUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
                  ),
                  const SizedBox(width: 8),
                  TextButton(onPressed: _pickAndUpload, child: const Text('Change')),
                ],
              ),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              controller: _price,
              decoration: const InputDecoration(labelText: 'Price (EGP)'),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              controller: _discount,
              decoration: const InputDecoration(labelText: 'Discount Price (optional)'),
              keyboardType: TextInputType.number,
            ),
            if (_categories == null || categoryItems.isEmpty)
              const CircularProgressIndicator()
            else
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Category'),
                items: categoryItems,
                onChanged: (val) => setState(() => _categoryId = val),
              ),
            TextField(
              controller: _sortOrder,
              decoration: const InputDecoration(labelText: 'Sort Order'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
      actions: [
        if (widget.existing != null)
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop((_MenuItemAction.delete, null)),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
