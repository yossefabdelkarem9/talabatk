import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/domain/entities/address_entity.dart';
import 'package:talabatak_customer/presentation/providers/address_provider.dart';
import 'package:talabatak_customer/presentation/providers/address_state.dart';
import 'package:talabatak_customer/presentation/screens/address/map_picker_screen.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';

/// Edit an existing address.
///
/// Receives an [AddressEntity] via GoRouter extras.
/// Pre-fills all form fields from the existing address.
class EditAddressScreen extends StatefulWidget {
  const EditAddressScreen({super.key, required this.address});

  final AddressEntity address;

  @override
  State<EditAddressScreen> createState() => _EditAddressScreenState();
}

class _EditAddressScreenState extends State<EditAddressScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _labelCtrl;
  late final TextEditingController _addressLine1Ctrl;
  late final TextEditingController _addressLine2Ctrl;
  late final TextEditingController _buildingCtrl;
  late final TextEditingController _floorCtrl;
  late final TextEditingController _apartmentCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _landmarkCtrl;
  late final TextEditingController _instructionsCtrl;

  late double _latitude;
  late double _longitude;
  String? _formattedAddress;
  String? _country;
  String? _street;
  late bool _isDefault;

  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;

  static const _labelOptions = ['المنزل', 'العمل', 'المسجد', 'آخر'];

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _labelCtrl = TextEditingController(text: a.label);
    _addressLine1Ctrl = TextEditingController(text: a.addressLine1);
    _addressLine2Ctrl =
        TextEditingController(text: a.addressLine2 ?? '');
    _buildingCtrl =
        TextEditingController(text: a.buildingNumber ?? '');
    _floorCtrl = TextEditingController(text: a.floor ?? '');
    _apartmentCtrl = TextEditingController(text: a.apartment ?? '');
    _cityCtrl = TextEditingController(text: a.city ?? '');
    _areaCtrl = TextEditingController(text: a.area ?? '');
    _landmarkCtrl = TextEditingController(text: a.landmark ?? '');
    _instructionsCtrl =
        TextEditingController(text: a.instructions ?? '');
    _latitude = a.latitude;
    _longitude = a.longitude;
    _formattedAddress = a.formattedAddress;
    _country = a.country;
    _street = a.street;
    _isDefault = a.isDefault;

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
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
      extra: {'latitude': _latitude, 'longitude': _longitude},
    );
    if (result != null && mounted) {
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
        _formattedAddress = result.formattedAddress;
        _country = result.country;
        _street = result.street;
        _addressLine1Ctrl.text = result.formattedAddress;
        if (result.building?.isNotEmpty == true) {
          _buildingCtrl.text = result.building!;
        }
        if (result.area?.isNotEmpty == true) {
          _areaCtrl.text = result.area!;
        }
        if (result.city?.isNotEmpty == true) {
          _cityCtrl.text = result.city!;
        }
      });
    }
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final updated = widget.address.copyWith(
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
      latitude: _latitude,
      longitude: _longitude,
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
      updatedAt: DateTime.now(),
    );

    final success =
        await context.read<AddressProvider>().updateAddress(updated);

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
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        title: Text('تعديل العنوان', style: AppTypography.titleLarge),
      ),
      body: Consumer<AddressProvider>(
        builder: (context, provider, _) => FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Map Button ──────────────────────────────────
                  _buildMapButton(),
                  const SizedBox(height: 24),

                  // ── Label ───────────────────────────────────────
                  _sectionTitle('التصنيف'),
                  const SizedBox(height: 10),
                  _buildLabelChips(),
                  const SizedBox(height: 20),

                  // ── Address Lines ───────────────────────────────
                  _sectionTitle('تفاصيل العنوان'),
                  const SizedBox(height: 10),
                  _field(_addressLine1Ctrl, 'العنوان الأساسي *', '',
                      validator: (v) =>
                          (v?.isEmpty ?? true) ? 'مطلوب' : null),
                  const SizedBox(height: 12),
                  _field(_addressLine2Ctrl, 'العنوان الثانوي', ''),

                  const SizedBox(height: 20),
                  _sectionTitle('المبنى والطابق'),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: _field(_buildingCtrl, 'المبنى', '')),
                    const SizedBox(width: 12),
                    Expanded(child: _field(_floorCtrl, 'الطابق', '')),
                    const SizedBox(width: 12),
                    Expanded(child: _field(_apartmentCtrl, 'الشقة', '')),
                  ]),

                  const SizedBox(height: 20),
                  _sectionTitle('المدينة والمنطقة'),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: _field(_cityCtrl, 'المدينة', '')),
                    const SizedBox(width: 12),
                    Expanded(child: _field(_areaCtrl, 'المنطقة', '')),
                  ]),
                  const SizedBox(height: 12),
                  _field(_landmarkCtrl, 'معلم قريب', ''),

                  const SizedBox(height: 20),
                  _sectionTitle('تعليمات التوصيل'),
                  const SizedBox(height: 10),
                  _field(_instructionsCtrl, 'تعليمات للسائق', '',
                      maxLines: 2),

                  const SizedBox(height: 20),
                  _buildDefaultSwitch(),
                  const SizedBox(height: 32),

                  AppButton(
                    label: 'حفظ التعديلات',
                    isLoading: provider.isLoading,
                    onPressed: provider.isLoading ? null : _onSave,
                    icon: const Icon(Icons.check_rounded,
                        color: Colors.white, size: 20),
                  ),
                  SizedBox(height: MediaQuery.paddingOf(context).bottom + 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMapButton() {
    return GestureDetector(
      onTap: _openMapPicker,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.electricBlue),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.edit_location_alt_rounded,
                color: AppColors.electricBlue, size: 24),
            const SizedBox(width: 12),
            Text('تعديل الموقع على الخريطة',
                style: AppTypography.titleMedium
                    .copyWith(color: AppColors.electricBlue)),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: AppTypography.labelLarge
            .copyWith(color: AppColors.textSecondary),
      );

  Widget _buildLabelChips() {
    return Wrap(
      spacing: 10,
      children: _labelOptions.map((option) {
        final selected = _labelCtrl.text == option;
        return ChoiceChip(
          label: Text(option),
          selected: selected,
          onSelected: (v) {
            if (v) setState(() => _labelCtrl.text = option);
          },
          selectedColor: AppColors.electricBlue,
          backgroundColor: AppColors.surface,
          side: BorderSide(
              color:
                  selected ? AppColors.electricBlue : AppColors.border),
          labelStyle: AppTypography.bodyMedium.copyWith(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight:
                selected ? FontWeight.w700 : FontWeight.w400,
          ),
        );
      }).toList(),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    String hint, {
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      style: AppTypography.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: AppTypography.labelSmall
            .copyWith(color: AppColors.textSecondary),
        hintStyle:
            AppTypography.bodyMedium.copyWith(color: AppColors.textHint),
        filled: true,
        fillColor: AppColors.surfaceElevated,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
                color: AppColors.electricBlue, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.error)),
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
            onChanged: widget.address.isDefault
                ? null // Can't un-default the current default directly
                : (v) => setState(() => _isDefault = v),
            activeTrackColor: AppColors.electricBlue,
          ),
        ],
      ),
    );
  }
}
