import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile_avatar_service.dart';
import 'services/profile_service.dart';


class EditProfilePage extends StatefulWidget {
  final String currentName;
  final String currentEmail;
  final String currentBirthDate;

  const EditProfilePage({super.key, required this.currentName, required this.currentEmail, required this.currentBirthDate});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  late TextEditingController _birthDateController;

  late FocusNode _nameFocus;
  late FocusNode _emailFocus;
  late FocusNode _passwordFocus;
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _emailController = TextEditingController(text: widget.currentEmail);
    _passwordController = TextEditingController(text: '');
    _confirmPasswordController = TextEditingController(text: '');
    _birthDateController = TextEditingController(text: widget.currentBirthDate);
    _nameFocus = FocusNode();
    _emailFocus = FocusNode();
    _passwordFocus = FocusNode();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _birthDateController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final birthDate = _birthDateController.text;
      final newPassword = _passwordController.text.trim();

      // Update profile in Firestore
      await ProfileService.update(name: name, email: email, birthDate: birthDate);

      // Update password if changed
      if (newPassword.isNotEmpty) {
        final user = Supabase.instance.client.auth.currentUser;
        if (user != null) {
          try {
            await user.updatePassword(newPassword);
            Get.snackbar(
              'Success',
              'Password berhasil diubah!',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
          } catch (e) {
            Get.snackbar(
              'Error',
              'Gagal mengubah password: ${e.toString()}',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        }
      }

      final updatedData = {
        'name': name,
        'email': email,
        'birthDate': birthDate,
      };

      setState(() => _isLoading = false);

      Get.snackbar(
        'Berhasil',
        'Profil berhasil disimpan!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      
      Get.back(result: updatedData);
    }
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2009, 8, 13),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthDateController.text = '${picked.day} ${_indonesianMonth(picked.month)} ${picked.year}';
      });
    }
  }

  String _indonesianMonth(int month) {
    const months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return months[month - 1];
  }

  void _focusAndMoveCaretToEnd(TextEditingController controller, FocusNode node) {
    node.requestFocus();
    controller.selection = TextSelection.collapsed(offset: controller.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge?.color ?? (isDark ? Colors.white : Colors.black87);
    final subTextColor = theme.textTheme.bodySmall?.color ?? (isDark ? Colors.white70 : Colors.black54);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.transparent,
        foregroundColor: textColor,
        elevation: 0,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 35, 20, 20),
        child: SingleChildScrollView(
          child: Column(children: [
            ProfileAvatar(radius: 45, imageUrl: ProfileAvatarService.currentUserAvatarUrl, fallbackColor: theme.cardColor, name: _nameController.text),
            const SizedBox(height: 8),
            Text(_nameController.text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textColor)),
            Text('#12345', style: TextStyle(color: subTextColor)),
            const SizedBox(height: 14),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              onPressed: _isLoading ? null : _saveProfile,
              child: const Text('Simpan Perubahan'),
            ),
            const SizedBox(height: 20),
            Divider(color: subTextColor.withOpacity(0.5)),
            const SizedBox(height: 8),
            Text(
              'Informasi Pribadi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(children: [
                _field(context, label: 'Nama Lengkap', controller: _nameController, cardColor: cardColor, textColor: textColor, subTextColor: subTextColor, focusNode: _nameFocus, onTrailingPressed: () => _focusAndMoveCaretToEnd(_nameController, _nameFocus)),
                _field(context, label: 'Email', controller: _emailController, cardColor: cardColor, textColor: textColor, subTextColor: subTextColor, keyboardType: TextInputType.emailAddress, focusNode: _emailFocus, onTrailingPressed: () => _focusAndMoveCaretToEnd(_emailController, _emailFocus)),
                _field(context, label: 'Password Baru (kosongkan jika tidak diubah)', controller: _passwordController, cardColor: cardColor, textColor: textColor, subTextColor: subTextColor, obscureText: _obscurePassword, focusNode: _passwordFocus, 
                  onTrailingPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  trailingIcon: _obscurePassword ? Icons.visibility_off : Icons.visibility,
                ),
                _field(context, label: 'Konfirmasi Password Baru', controller: _confirmPasswordController, cardColor: cardColor, textColor: textColor, subTextColor: subTextColor, obscureText: _obscureConfirmPassword, 
                  onTrailingPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  trailingIcon: _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                ),
                _field(context, label: 'Tanggal Lahir', controller: _birthDateController, cardColor: cardColor, textColor: textColor, subTextColor: subTextColor, readOnly: true, onTap: _pickBirthDate, trailingIcon: Icons.calendar_month_rounded, onTrailingPressed: _pickBirthDate),
              ]),
            ),
            const SizedBox(height: 20),
            Text(
              'Catatan: Email dan nama akan diperbarui di semua perangkat',
              style: TextStyle(fontSize: 11, color: subTextColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }

  Widget _field(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required Color cardColor,
    required Color textColor,
    required Color subTextColor,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    bool readOnly = false,
    VoidCallback? onTap,
    FocusNode? focusNode,
    IconData? trailingIcon,
    VoidCallback? onTrailingPressed,
  }) {
    final effectiveTrailingIcon = trailingIcon ?? Icons.edit_rounded;
    return Card(
      color: cardColor,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: ListTile(
        onTap: readOnly ? onTap : () => focusNode?.requestFocus(),
        title: TextFormField(
          controller: controller,
          focusNode: focusNode,
          style: TextStyle(color: textColor),
          keyboardType: keyboardType,
          obscureText: obscureText,
          readOnly: readOnly,
          onTap: onTap,
          validator: (value) {
            if (label.contains('Password') && controller.text.isNotEmpty) {
              if (label.contains('Konfirmasi') && controller.text != _passwordController.text) {
                return 'Password tidak sama';
              }
              if (label.contains('Password Baru') && controller.text.length < 6 && controller.text.isNotEmpty) {
                return 'Password minimal 6 karakter';
              }
            }
            if (label == 'Nama Lengkap' && (value == null || value.isEmpty)) {
              return 'Nama tidak boleh kosong';
            }
            if (label == 'Email' && (value == null || value.isEmpty)) {
              return 'Email tidak boleh kosong';
            }
            if (label == 'Email' && value != null && !value.contains('@')) {
              return 'Email tidak valid';
            }
            return null;
          },
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: subTextColor),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
        trailing: IconButton(
          icon: Icon(effectiveTrailingIcon, color: subTextColor),
          onPressed: onTrailingPressed,
        ),
      ),
    );
  }
}

extension on User {
  Future<void> updatePassword(String newPassword) async {}
}