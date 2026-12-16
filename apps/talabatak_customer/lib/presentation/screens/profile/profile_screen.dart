import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/usecases/storage/pick_image_usecase.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/profile_state.dart';
import '../../widgets/buttons/app_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.isNested = false});
  
  final bool isNested;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded),
                title: const Text('التقاط صورة', style: AppTypography.bodyLarge),
                onTap: () {
                  context.pop();
                  _updateImage(ImageSourceType.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: const Text('اختيار من المعرض', style: AppTypography.bodyLarge),
                onTap: () {
                  context.pop();
                  _updateImage(ImageSourceType.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_rounded, color: AppColors.error),
                title: const Text('حذف الصورة', style: AppTypography.bodyLarge),
                onTap: () {
                  context.pop();
                  _deleteImage();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _updateImage(ImageSourceType source) async {
    final authProvider = context.read<AuthProvider>();
    final profileProvider = context.read<ProfileProvider>();
    await profileProvider.updateProfilePicture(authProvider, source);
    _showSnackBarIfNeeded();
  }

  Future<void> _deleteImage() async {
    final authProvider = context.read<AuthProvider>();
    final profileProvider = context.read<ProfileProvider>();
    await profileProvider.removeProfilePicture(authProvider);
    _showSnackBarIfNeeded();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    final authProvider = context.read<AuthProvider>();
    final profileProvider = context.read<ProfileProvider>();
    
    await profileProvider.updateProfileDetails(
      authProvider,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
    );
    _showSnackBarIfNeeded();
  }

  void _showSnackBarIfNeeded() {
    final state = context.read<ProfileProvider>().state;
    if (state is ProfileSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message), backgroundColor: AppColors.success),
      );
      context.read<ProfileProvider>().resetState();
    } else if (state is ProfileError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
      );
      context.read<ProfileProvider>().resetState();
    }
  }

  Future<void> _signOut() async {
    await context.read<AuthProvider>().signOut();
    if (mounted) context.go(RouteConstants.splash);
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الحساب', style: AppTypography.headlineSmall),
        content: const Text('هل أنت متأكد من رغبتك في حذف الحساب؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('حذف', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final success = await context.read<AuthProvider>().deleteAccount();
    if (success && mounted) {
      context.go(RouteConstants.splash);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final profileState = context.watch<ProfileProvider>().state;
    final isLoading = profileState is ProfileLoading;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('لا يوجد مستخدم مسجل')));
    }

    return Scaffold(
      backgroundColor: widget.isNested ? Colors.transparent : AppColors.background,
      appBar: widget.isNested ? null : AppBar(
        title: const Text('الملف الشخصي', style: AppTypography.titleLarge),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (widget.isNested) ...[
                const SizedBox(height: 16),
                const Text('الملف الشخصي', style: AppTypography.titleLarge),
                const SizedBox(height: 32),
              ],
              // Avatar
              GestureDetector(
                onTap: isLoading ? null : _showImageSourceDialog,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: AppColors.surface,
                      backgroundImage: user.photoUrl != null && user.photoUrl!.isNotEmpty
                          ? CachedNetworkImageProvider(user.photoUrl!)
                          : null,
                      child: user.photoUrl == null || user.photoUrl!.isEmpty
                          ? const Icon(Icons.person_rounded, size: 60, color: AppColors.textDisabled)
                          : null,
                    ),
                    if (isLoading)
                      const Positioned.fill(
                        child: CircularProgressIndicator(
                          color: AppColors.electricBlue,
                        ),
                      ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.electricBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              // Inputs
              TextFormField(
                controller: _nameController,
                keyboardType: TextInputType.name,
                decoration: InputDecoration(
                  labelText: 'الاسم بالكامل',
                  hintText: 'أدخل اسمك',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'الرجاء إدخال اسم صحيح';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  hintText: 'أدخل بريدك الإلكتروني',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty && !value.contains('@')) {
                    return 'الرجاء إدخال بريد إلكتروني صحيح';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                initialValue: user.phone ?? 'غير متوفر',
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'رقم الهاتف',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // Save
              AppButton(
                label: 'حفظ التعديلات',
                onPressed: isLoading ? null : _saveProfile,
                isLoading: isLoading,
              ),
              const SizedBox(height: 16),
              
              // Sign Out
              AppButton(
                label: 'تسجيل الخروج',
                onPressed: isLoading ? null : _signOut,
                variant: AppButtonVariant.outline,
                icon: const Icon(Icons.logout_rounded, color: AppColors.electricBlue),
              ),
              const SizedBox(height: 16),
              
              // Delete Account
              TextButton.icon(
                onPressed: isLoading ? null : _deleteAccount,
                icon: const Icon(Icons.delete_forever_rounded, color: AppColors.error),
                label: Text('حذف الحساب', style: AppTypography.bodyMedium.copyWith(color: AppColors.error)),
              )
            ],
          ),
        ),
      ),
    );
  }
}
