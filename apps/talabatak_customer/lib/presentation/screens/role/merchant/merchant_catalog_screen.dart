import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:talabatak_customer/data/models/menu_item_model.dart';

/// Merchant catalog backed by merchants/{merchantId}/products — the exact
/// sub-collection the customer app streams (MenuItemRepositoryImpl reads
/// merchants/*′/products), so saved items appear immediately in the
/// customer storefront.
class MerchantCatalogScreen extends StatelessWidget {
  const MerchantCatalogScreen({
    super.key,
    required this.merchantId,
    required this.uid,
  });

  final String merchantId;
  final String uid;

  @override
  Widget build(BuildContext context) {
    final menuRef = FirebaseFirestore.instance
        .collection('merchants')
        .doc(merchantId)
        .collection('products');

    return Stack(
      children: [
        StreamBuilder<QuerySnapshot>(
          stream: menuRef.orderBy('sortOrder').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('خطأ: ${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data!.docs;
            if (docs.isEmpty) {
              return const Center(
                  child: Text('لا توجد منتجات. أضف منتجاً!'));
            }

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final item = MenuItemModel.fromFirestore(
                  docs[index].data() as Map<String, dynamic>,
                  docs[index].id,
                  merchantId,
                );

                return ListTile(
                  leading: (item.imageUrl ?? '').isNotEmpty
                      ? Image.network(
                          item.imageUrl!,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.fastfood),
                        )
                      : const Icon(Icons.fastfood),
                  title: Text(item.name),
                  subtitle: Text(
                    '${item.price.toStringAsFixed(2)} ج.م'
                    '${item.discountPrice != null ? ' → ${item.discountPrice!.toStringAsFixed(2)}' : ''}'
                    ' | ${item.isAvailable ? 'متاح' : 'مخفي'}',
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
                            _showProductDialog(context, existing: item),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
        Positioned(
          bottom: 16,
          left: 0,
          right: 0,
          child: Center(
            child: FloatingActionButton.extended(
              heroTag: 'addProduct',
              onPressed: () => _showProductDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('منتج جديد'),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showProductDialog(
    BuildContext context, {
    MenuItemModel? existing,
  }) async {
    final result = await showDialog<(_MenuItemAction, MenuItemModel?)>(
      context: context,
      builder: (context) => _ProductDialog(
        merchantId: merchantId,
        uid: uid,
        existing: existing,
      ),
    );

    if (result == null) return;
    final (action, item) = result;
    final menuRef = FirebaseFirestore.instance
        .collection('merchants')
        .doc(merchantId)
        .collection('products');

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
  const _ProductDialog({
    required this.merchantId,
    required this.uid,
    this.existing,
  });

  final String merchantId;
  final String uid;
  final MenuItemModel? existing;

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
    _sortOrder =
        TextEditingController(text: e != null ? e.sortOrder.toString() : '0');
    _description = TextEditingController(text: e?.description ?? '');
    _imageUrl = e?.imageUrl ?? '';
    _categoryId = (e?.categoryId ?? '').isEmpty ? null : e?.categoryId;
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
    setState(() => _uploading = true);
    try {
      final picked = await ImagePicker().pickImage(
          source: ImageSource.gallery, maxWidth: 900, imageQuality: 80);
      if (picked == null) {
        setState(() => _uploading = false);
        return;
      }

      final ref = FirebaseStorage.instance
          .ref('merchant_products/${widget.uid}')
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
        _error = 'فشل رفع الصورة: $e';
      });
    }
  }

  bool get _formValid =>
      _name.text.trim().isNotEmpty &&
      _categoryId != null &&
      (double.tryParse(_price.text) ?? -1) > 0;

  void _save() {
    if (!_formValid) {
      setState(() => _error = 'الاسم والتصنيف وسعر موجب مطلوبة.');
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
      sortOrder: int.tryParse(_sortOrder.text.trim()) ??
          widget.existing?.sortOrder ??
          0,
    );
    Navigator.of(context).pop((_MenuItemAction.save, item));
  }

  @override
  Widget build(BuildContext context) {
    final categoryItems =
        (_categories?.docs ?? const <QueryDocumentSnapshot<Map<String, dynamic>>>[])
            .map((d) => DropdownMenuItem<String>(
                  value: d.id,
                  child: Text('${d['icon'] ?? ''} ${d['name'] ?? ''}'),
                ))
            .toList();

    return AlertDialog(
      title: Text(widget.existing == null ? 'إضافة منتج' : 'تعديل منتج'),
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
                label: const Text('اختر صورة'),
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
                  TextButton(
                      onPressed: _pickAndUpload,
                      child: const Text('تغيير')),
                ],
              ),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'الاسم'),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              controller: _price,
              decoration: const InputDecoration(labelText: 'السعر (ج.م)'),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              controller: _discount,
              decoration:
                  const InputDecoration(labelText: 'سعر الخصم (اختياري)'),
              keyboardType: TextInputType.number,
            ),
            if (_categories == null || categoryItems.isEmpty)
              const CircularProgressIndicator()
            else
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'التصنيف'),
                items: categoryItems,
                onChanged: (val) => setState(() => _categoryId = val),
              ),
            TextField(
              controller: _sortOrder,
              decoration: const InputDecoration(labelText: 'الترتيب'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'الوصف'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child:
                    Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
      actions: [
        if (widget.existing != null)
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop((_MenuItemAction.delete, null)),
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
