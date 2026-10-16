import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../providers/merchant_auth_provider.dart';
import '../../../data/models/product_model.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final merchantId = context.watch<MerchantAuthProvider>().merchantProfile?.id;
    if (merchantId == null) return const SizedBox();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductDialog(context, merchantId, null),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('merchants')
            .doc(merchantId)
            .collection('products')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('No products. Add some!'));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final product = ProductModel.fromJson(docs[index].data() as Map<String, dynamic>, docs[index].id);

              return ListTile(
                title: Text(product.name),
                subtitle: Text('${product.price} EGP | Stock: ${product.stock}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: product.isAvailable,
                      onChanged: (val) {
                        FirebaseFirestore.instance
                            .collection('merchants')
                            .doc(merchantId)
                            .collection('products')
                            .doc(product.id)
                            .update({'isAvailable': val});
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showProductDialog(context, merchantId, product),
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

  void _showProductDialog(BuildContext context, String merchantId, ProductModel? product) {
    final nameController = TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(text: product?.price.toString() ?? '');
    final categoryController = TextEditingController(text: product?.category ?? '');
    final stockController = TextEditingController(text: product?.stock.toString() ?? '100');
    final descController = TextEditingController(text: product?.description ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product == null ? 'Add Product' : 'Edit Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price')),
              TextField(controller: categoryController, decoration: const InputDecoration(labelText: 'Category')),
              TextField(controller: stockController, decoration: const InputDecoration(labelText: 'Stock')),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
            ],
          ),
        ),
        actions: [
          if (product != null)
            TextButton(
              onPressed: () {
                FirebaseFirestore.instance
                    .collection('merchants')
                    .doc(merchantId)
                    .collection('products')
                    .doc(product.id)
                    .delete();
                Navigator.pop(context);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ElevatedButton(
            onPressed: () {
              final newProduct = ProductModel(
                id: product?.id ?? FirebaseFirestore.instance.collection('merchants').doc(merchantId).collection('products').doc().id,
                merchantId: merchantId,
                name: nameController.text,
                description: descController.text,
                price: double.tryParse(priceController.text) ?? 0.0,
                discountPrice: 0.0,
                images: product?.images ?? [],
                category: categoryController.text,
                stock: int.tryParse(stockController.text) ?? 0,
                isAvailable: product?.isAvailable ?? true,
                createdAt: product?.createdAt ?? DateTime.now(),
                updatedAt: DateTime.now(),
              );

              final json = newProduct.toJson();
              json['sortOrder'] = 0; // Add sortOrder dynamically to sync with Customer UI needs

              FirebaseFirestore.instance
                  .collection('merchants')
                  .doc(merchantId)
                  .collection('products')
                  .doc(newProduct.id)
                  .set(json);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }
}
