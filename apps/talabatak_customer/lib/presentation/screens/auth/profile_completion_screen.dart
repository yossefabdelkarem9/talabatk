import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/di/service_locator.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/core/utils/validators.dart';
import 'package:talabatak_customer/data/services/storage_service.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/auth_state.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';

/// Profile completion screen — required after first sign-in.
///
/// Collects display name and optional profile photo.
/// On success, GoRouter guard redirects to home automatically.
///
/// ─── Web Compatibility ────────────────────────────────────────────────
/// No [dart:io] imports. Uses [XFile] + [Uint8List] for cross-platform
/// image handling. Image display uses [Image.memory] on web and mobile.
class ProfileCompletionScreen extends StatefulWidget {
  const ProfileCompletionScreen({super.key});

  @override
  State<ProfileCompletionScreen> createState() =>
      _ProfileCompletionScreenState();
}

class _ProfileCompletionScreenState extends State<ProfileCompletionScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nameFocus = FocusNode();

  // XFile — works on Android, iOS, and Web (no dart:io File)
  XFile? _selectedImage;
  Uint8List? _imageBytes; // Pre-loaded bytes for cross-platform display
  String? _uploadedPhotoUrl;
  bool _isUploadingImage = false;

  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeIn));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _entryCtrl.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _nameFocus.requestFocus();
      // Pre-fill name if user signed in with Google
      final user = context.read<AuthProvider>().currentUser;
      if (user?.name != null && user!.name!.isNotEmpty) {
        _nameController.text = user.name!;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    final storageService = sl<StorageService>();
    final result = fromCamera
        ? await storageService.pickImageFromCamera()
        : await storageService.pickImageFromGallery();

    result.fold(
      (failure) => _showError(failure.message),
      (xFile) async {
        // Read bytes immediately — works on web and mobile
        final bytes = await xFile.readAsBytes();
        if (mounted) {
          setState(() {
            _selectedImage = xFile;
            _imageBytes = bytes;
            _uploadedPhotoUrl = null; // invalidate old URL
          });
        }
      },
    );
  }

  void _showImagePicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: AppColors.electricBlue),
              title:
                  Text('اختر من المعرض', style: AppTypography.titleMedium),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(fromCamera: false);
              },
            ),
            // Camera only on non-web platforms
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded,
                    color: AppColors.electricBlue),
                title:
                    Text('التقط صورة', style: AppTypography.titleMedium),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(fromCamera: true);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _onSave(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final uid = auth.currentUser?.uid;
    if (uid == null) return;

    String? photoUrl = _uploadedPhotoUrl;

    // Upload image if selected and not yet uploaded
    if (_selectedImage != null && _uploadedPhotoUrl == null) {
      setState(() => _isUploadingImage = true);
      final storageService = sl<StorageService>();
      final uploadResult = await storageService.uploadProfilePicture(
        uid: uid,
        imageFile: _selectedImage!,
        onProgress: (_) {},
      );
      if (mounted) setState(() => _isUploadingImage = false);

      if (!mounted) return;

      bool uploadFailed = false;
      uploadResult.fold(
        (failure) {
          _showError(failure.message);
          uploadFailed = true;
        },
        (url) => photoUrl = url,
      );
      if (uploadFailed) return;
    }

    if (!mounted) return;

    await auth.updateProfile(
      name: _nameController.text.trim(),
      photoUrl: photoUrl,
    );

    if (!mounted) return;

    // Safe pattern-match — no 'as' cast
    final currentState = auth.state;
    if (currentState is AuthError) {
      _showError(currentState.message);
      auth.clearError();
    }
    // GoRouter guard navigates to /home when profile is complete
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppTypography.bodyMedium),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final isLoading = auth.isLoading || _isUploadingImage;
          return FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 40),

                        Text('أكمل ملفك الشخصي',
                            style: AppTypography.displaySmall),
                        const SizedBox(height: 8),
                        Text(
                          'نحتاج بعض المعلومات لإكمال تسجيلك',
                          style: AppTypography.bodyMedium
                              .copyWith(color: AppColors.textSecondary),
                        ),

                        const SizedBox(height: 40),

                        Center(child: _buildAvatarPicker(auth)),

                        const SizedBox(height: 40),

                        Text('الاسم الكامل',
                            style: AppTypography.labelLarge
                                .copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _nameController,
                          focusNode: _nameFocus,
                          enabled: !isLoading,
                          textInputAction: TextInputAction.done,
                          style: AppTypography.bodyLarge,
                          decoration: InputDecoration(
                            hintText: 'محمد أحمد',
                            hintStyle: AppTypography.bodyLarge
                                .copyWith(color: AppColors.textHint),
                            filled: true,
                            fillColor: AppColors.surfaceElevated,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 18),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                  color: AppColors.electricBlue, width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide:
                                  const BorderSide(color: AppColors.error),
                            ),
                          ),
                          validator: AppValidators.name,
                        ),

                        const SizedBox(height: 48),

                        AppButton(
                          label: 'حفظ وتابع',
                          isLoading: isLoading,
                          onPressed: isLoading ? null : () => _onSave(auth),
                          icon: const Icon(Icons.check_rounded,
                              color: Colors.white, size: 20),
                        ),

                        SizedBox(
                            height: MediaQuery.paddingOf(context).bottom + 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatarPicker(AuthProvider auth) {
    final user = auth.currentUser;
    return GestureDetector(
      onTap: _showImagePicker,
      child: Stack(
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricBlue.withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            // Image.memory works on both web and mobile
            child: _imageBytes != null
                ? ClipOval(
                    child: Image.memory(_imageBytes!, fit: BoxFit.cover))
                : (user?.photoUrl != null
                    ? ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: user!.photoUrl!,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) =>
                              _defaultAvatarIcon(),
                        ))
                    : _defaultAvatarIcon()),
          ),
          Positioned(
            bottom: 4,
            right: 4,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.electricBlue,
              ),
              child: const Icon(Icons.camera_alt_rounded,
                  color: Colors.white, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultAvatarIcon() => const Icon(
        Icons.person_rounded,
        size: 56,
        color: Colors.white,
      );
}
