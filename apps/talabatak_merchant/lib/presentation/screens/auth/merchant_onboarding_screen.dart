import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/merchant_auth_provider.dart';
import '../../../data/models/merchant_model.dart';

class MerchantOnboardingScreen extends StatefulWidget {
  const MerchantOnboardingScreen({super.key});

  @override
  State<MerchantOnboardingScreen> createState() => _MerchantOnboardingScreenState();
}

class _MerchantOnboardingScreenState extends State<MerchantOnboardingScreen> {
  int _currentStep = 0;

  final _storeNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedStoreType = 'restaurant';
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  final List<String> storeTypes = [
    'restaurant',
    'supermarket',
    'pharmacy',
    'bakery',
    'coffee',
    'flowers',
    'grocery',
    'pets'
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<MerchantAuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Store Onboarding')),
      body: Stepper(
        type: StepperType.vertical,
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < 3) {
            setState(() => _currentStep += 1);
          } else {
            _submitOnboarding(auth);
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep -= 1);
          }
        },
        steps: [
          Step(
            title: const Text('Store Information'),
            content: Column(
              children: [
                TextField(controller: _storeNameController, decoration: const InputDecoration(labelText: 'Store Name')),
                TextField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Description')),
                DropdownButtonFormField<String>(
                  initialValue: _selectedStoreType,
                  items: storeTypes.map((type) => DropdownMenuItem(value: type, child: Text(type.toUpperCase()))).toList(),
                  onChanged: (val) => setState(() => _selectedStoreType = val!),
                  decoration: const InputDecoration(labelText: 'Store Type'),
                )
              ],
            ),
            isActive: _currentStep >= 0,
          ),
          Step(
            title: const Text('Location'),
            content: Column(
              children: [
                TextField(controller: _addressController, decoration: const InputDecoration(labelText: 'Full Address')),
                const Text('Map Picker Placeholder: Lat 30.0, Lng 31.0'), // Real MapPicker will be integrated later
              ],
            ),
            isActive: _currentStep >= 1,
          ),
          Step(
            title: const Text('Branding'),
            content: const Text('Image Uploader Placeholder for Logo and Cover'),
            isActive: _currentStep >= 2,
          ),
          Step(
            title: const Text('Contact Information'),
            content: TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone Number')),
            isActive: _currentStep >= 3,
          ),
        ],
      ),
    );
  }

  Future<void> _submitOnboarding(MerchantAuthProvider auth) async {
    final model = MerchantModel(
      id: '',
      ownerUid: auth.user!.uid,
      storeName: _storeNameController.text,
      storeType: _selectedStoreType,
      phone: _phoneController.text,
      email: auth.user!.email ?? '',
      logo: '',
      coverImage: '',
      description: _descriptionController.text,
      address: _addressController.text,
      latitude: 30.0, // Hardcoded for now until map picker
      longitude: 31.0,
      isApproved: false, // Must be approved by admin
      isOpen: false,
      openingHours: '9 AM - 10 PM',
      rating: 5.0,
      createdAt: DateTime.now(),
    );

    final success = await auth.completeOnboarding(model);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Store created! Waiting for Admin Approval.')));
      context.go('/');
    }
  }
}
