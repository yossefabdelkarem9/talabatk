import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/domain/entities/address_entity.dart';
import 'package:talabatak_customer/presentation/providers/address_provider.dart';
import 'package:talabatak_customer/presentation/providers/address_state.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/screens/address/map_picker_screen.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';

/// Add new address screen.
///
/// Integrates with [MapPickerScreen] to set coordinates and primary address.
/// Collects: label, addressLine1 (from map or typed), addressLine2,
/// buildingNumber, floor, apartment, city, area, landmark, instructions.
class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _labelCtrl = TextEditingController(text: 'المنزل');
  final _addressLine1Ctrl = TextEditingController();
  final _addressLine2Ctrl = TextEditingController();
  final _buildingCtrl = TextEditingController();
  final _floorCtrl = TextEditingController();
  final _apartmentCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _instructionsCtrl = TextEditingController();

  double? _latitude;
  double? _longitude;
  String? _formattedAddress;
  String? _country;
  String? _street;
  bool _isDefault = false;

  late final AnimationController _entryCtrl;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;

  static const _labelOptions = ['المنزل', 'العمل', 'المسجد', 'آخر'];

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    for (final c in [
      _labelCtrl, _addressLine1Ctrl, _addressLine2Ctrl, _buildingCtrl,
      _floorCtrl, _apartmentCtrl, _cityCtrl, _areaCtrl,
      _landmarkCtrl, _instructionsCtrl,
    ]) {
      c.dispose();
    }
    _entryCtrl.dispose();
    super.dispose();
  }

  Future<void> _openMapPicker() async {
    final result = await context.push<MapPickerResult>(
      RouteConstants.mapPicker,
      extra: {
        if (_latitude != null) 'latitude': _latitude,
        if (_longitude != null) 'longitude': _longitude,
      },
    );

    if (result != null && mounted) {
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
        _formattedAddress = result.formattedAddress;
        _country = result.country;
        _street = result.street;
        _addressLine1Ctrl.text = result.formattedAddress;
        if (result.building != null) _buildingCtrl.text = result.building!;
        if (result.area != null) _areaCtrl.text = result.area!;
        if (result.city != null) _cityCtrl.text = result.city!;
      });
    }
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_latitude == null || _longitude == null) {
      _showError('يجب تحديد الموقع على الخريطة أولاً');
      return;
    }

    FocusScope.of(context).unfocus();

    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null) return;

    final address = AddressEntity(
      id: const Uuid().v4(),
      userId: uid,
      label: _labelCtrl.text.trim(),
      addressLine1: _addressLine1Ctrl.text.trim(),
      addressLine2: _addressLine2Ctrl.text.trim().isEmpty
          ? null
          : _addressLine2Ctrl.text.trim(),
      buildingNumber: _buildingCtrl.text.trim().isEmpty
          ? null
          : _buildingCtrl.text.trim(),
      floor: _floorCtrl.text.trim().isEmpty ? null : _floorCtrl.text.trim(),
      apartment: _apartmentCtrl.text.trim().isEmpty
          ? null
          : _apartmentCtrl.text.trim(),
      latitude: _latitude!,
      longitude: _longitude!,
      country: _country,
      city: _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
      area: _areaCtrl.text.trim().isEmpty ? null : _areaCtrl.text.trim(),
      street: _street,
      landmark: _landmarkCtrl.text.trim().isEmpty
          ? null
          : _landmarkCtrl.text.trim(),
      formattedAddress: _formattedAddress,
      isDefault: _isDefault,
      instructions: _instructionsCtrl.text.trim().isEmpty
          ? null
          : _instructionsCtrl.text.trim(),
    );

    final success =
        await context.read<AddressProvider>().addAddress(address);

    if (!mounted) return;
    if (success) {
      context.pop();
    } else {
      final state = context.read<AddressProvider>().state;
      if (state is AddressError) {
        _showError(state.message);
        context.read<AddressProvider>().clearError();
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message, style: AppTypography.bodyMedium),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('عنوان جديد', style: AppTypography.titleLarge),
      ),
      body: Consumer<AddressProvider>(
        builder: (context, provider, _) {
          return FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Map Location Selector ─────────────────────
                      _buildMapSelector(),
                      const SizedBox(height: 24),

                      // ── Label Chips ───────────────────────────────
                      _buildSectionTitle('التصنيف'),
                      const SizedBox(height: 10),
                      _buildLabelChips(),
                      const SizedBox(height: 20),

                      // ── Address Lines ─────────────────────────────
                      _buildSectionTitle('تفاصيل العنوان'),
                      const SizedBox(height: 10),
                      _buildTextField(
                        controller: _addressLine1Ctrl,
                        label: 'العنوان الأساسي *',
                        hint: 'اسم الشارع أو المنطقة',
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'العنوان مطلوب'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _addressLine2Ctrl,
                        label: 'العنوان الثانوي',
                        hint: 'تفاصيل إضافية (اختياري)',
                      ),
                      const SizedBox(height: 20),

                      // ── Sub-location ──────────────────────────────
                      _buildSectionTitle('المبنى والطابق'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _buildingCtrl,
                              label: 'رقم المبنى',
                              hint: 'مثال: 12',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _floorCtrl,
                              label: 'الطابق',
                              hint: 'مثال: 3',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _apartmentCtrl,
                              label: 'الشقة',
                              hint: 'مثال: A2',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ── City / Area ───────────────────────────────
                      _buildSectionTitle('المدينة والمنطقة'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _cityCtrl,
                              label: 'المدينة',
                              hint: 'القاهرة',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _areaCtrl,
                              label: 'المنطقة',
                              hint: 'المعادي',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _landmarkCtrl,
                        label: 'معلم قريب',
                        hint: 'مثال: بجوار مسجد...',
                      ),
                      const SizedBox(height: 20),

                      // ── Delivery Instructions ─────────────────────
                      _buildSectionTitle('تعليمات التوصيل'),
                      const SizedBox(height: 10),
                      _buildTextField(
                        controller: _instructionsCtrl,
                        label: 'تعليمات للسائق',
                        hint: 'مثال: اتصل قبل الوصول بـ 10 دقائق',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 20),

                      // ── Default switch ────────────────────────────
                      _buildDefaultSwitch(),
                      const SizedBox(height: 32),

                      // ── Save ──────────────────────────────────────
                      AppButton(
                        label: 'حفظ العنوان',
                        isLoading: provider.isLoading,
                        onPressed: provider.isLoading ? null : _onSave,
                        icon: const Icon(Icons.check_rounded,
                            color: Colors.white, size: 20),
                      ),

                      SizedBox(
                          height:
                              MediaQuery.paddingOf(context).bottom + 8),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMapSelector() {
    return GestureDetector(
      onTap: _openMapPicker,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 140,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _latitude != null
                ? AppColors.electricBlue
                : AppColors.border,
          ),
        ),
        child: _latitude != null
            ? Stack(
                children: [
                  // Show coordinates confirm badge
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: AppColors.electricBlue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.location_on_rounded,
                              color: Colors.white, size: 26),
                        ),
                        const SizedBox(height: 8),
                        Text('تم تحديد الموقع',
                            style: AppTypography.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}',
                          style: AppTypography.caption
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.electricBlue.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('تغيير الموقع',
                          style: AppTypography.caption.copyWith(
                              color: AppColors.electricBlue)),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_location_alt_rounded,
                    color: AppColors.electricBlue,
                    size: 40,
                  ),
                  const SizedBox(height: 8),
                  Text('اضغط لتحديد الموقع على الخريطة',
                      style: AppTypography.titleMedium),
                  const SizedBox(height: 4),
                  Text('مطلوب',
                      style: AppTypography.caption
                          .copyWith(color: AppColors.error)),
                ],
              ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style:
          AppTypography.labelLarge.copyWith(color: AppColors.textSecondary),
    );
  }

  Widget _buildLabelChips() {
    return Wrap(
      spacing: 10,
      children: _labelOptions.map((option) {
        final selected = _labelCtrl.text == option;
        return ChoiceChip(
          label: Text(option),
          selected: selected,
          onSelected: (value) {
            if (value) setState(() => _labelCtrl.text = option);
          },
          selectedColor: AppColors.electricBlue,
          backgroundColor: AppColors.surface,
          side: BorderSide(
            color:
                selected ? AppColors.electricBlue : AppColors.border,
          ),
          labelStyle: AppTypography.bodyMedium.copyWith(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight:
                selected ? FontWeight.w700 : FontWeight.w400,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: AppTypography.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle:
            AppTypography.labelSmall.copyWith(color: AppColors.textSecondary),
        hintStyle:
            AppTypography.bodyMedium.copyWith(color: AppColors.textHint),
        filled: true,
        fillColor: AppColors.surfaceElevated,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.electricBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildDefaultSwitch() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded,
              color: AppColors.orangeAccent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('العنوان الافتراضي',
                    style: AppTypography.titleMedium),
                Text(
                  'سيتم استخدامه تلقائياً عند الطلب',
                  style: AppTypography.caption
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Switch(
            value: _isDefault,
            onChanged: (v) => setState(() => _isDefault = v),
            activeTrackColor: AppColors.electricBlue,
          ),
        ],
      ),
    );
  }
}
