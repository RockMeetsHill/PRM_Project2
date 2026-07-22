import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/glass_card.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _changePasswordCurrentController = TextEditingController();
  final _newPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      _nameController.text = auth.user?.displayName ?? '';
      _phoneController.text = auth.phoneNumber ?? '';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _changePasswordCurrentController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  Future<void> _uploadAvatar() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      if (!mounted) return;

      final auth = context.read<AuthProvider>();
      final success = await auth.uploadAvatar(bytes);

      if (!mounted) return;
      if (success) {
        _showSnackBar('Avatar uploaded successfully to Firebase Storage!');
      } else {
        _showSnackBar(auth.error ?? 'Failed to upload avatar to Firebase Storage', isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Error selecting avatar: $e', isError: true);
    }
  }

  Future<void> _updateProfile() async {
    final auth = context.read<AuthProvider>();
    final success = await auth.updateProfile(_nameController.text.trim(), _phoneController.text.trim());
    if (success) {
      _showSnackBar('Profile updated successfully!');
    } else {
      _showSnackBar(auth.error ?? 'Failed to update profile', isError: true);
    }
  }

  Future<void> _updatePassword() async {
    final currentPassword = _changePasswordCurrentController.text;
    final newPassword = _newPasswordController.text;

    if (currentPassword.isEmpty || newPassword.isEmpty) {
      _showSnackBar('Both current and new passwords are required', isError: true);
      return;
    }

    final auth = context.read<AuthProvider>();
    final success = await auth.updateUserPassword(currentPassword, newPassword);
    if (success) {
      _showSnackBar('Password updated successfully!');
      _changePasswordCurrentController.clear();
      _newPasswordController.clear();
    } else {
      _showSnackBar(auth.error ?? 'Failed to update password', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return BackgroundScaffold(
      appBar: AppBar(
        title: Text('Account Management', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: auth.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Profile Picture (Firebase Storage)'),
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
                            image: auth.user?.photoURL != null && auth.user!.photoURL!.isNotEmpty
                                ? DecorationImage(
                                    image: NetworkImage(auth.user!.photoURL!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: auth.user?.photoURL == null || auth.user!.photoURL!.isEmpty
                              ? Icon(Icons.person_rounded, size: 36, color: Theme.of(context).colorScheme.primary)
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _uploadAvatar,
                            icon: const Icon(Icons.cloud_upload_rounded, color: Colors.tealAccent),
                            label: Text(
                              'Upload Avatar to Storage',
                              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.tealAccent),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.tealAccent),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  _buildSectionTitle('General Information'),
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _buildTextField('Full Name', Icons.person_outline, _nameController),
                        const SizedBox(height: 16),
                        _buildTextField('Phone Number', Icons.phone_outlined, _phoneController),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _updateProfile,
                            style: _buttonStyle(context),
                            child: const Text('Save Profile'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  _buildSectionTitle('Change Password'),
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _buildTextField('New Password', Icons.lock_reset, _newPasswordController, isPassword: true),
                        const SizedBox(height: 16),
                        _buildTextField('Current Password (Required)', Icons.lock_outline, _changePasswordCurrentController, isPassword: true),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _updatePassword,
                            style: _buttonStyle(context),
                            child: const Text('Change Password'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  Widget _buildTextField(String label, IconData icon, TextEditingController controller, {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: GoogleFonts.inter(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: Colors.white70),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle(BuildContext context) {
    return ElevatedButton.styleFrom(
      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
