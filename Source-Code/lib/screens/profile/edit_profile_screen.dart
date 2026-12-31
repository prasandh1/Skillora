import 'package:material_ui/material_ui.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/user_profile.dart';
import '../../utils/validators.dart';

typedef SaveProfileCallback = Future<String?> Function(UserProfile updatedProfile);

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.profile,
    required this.onSave,
  });

  final UserProfile profile;
  final SaveProfileCallback onSave;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(text: widget.profile.fullName);
  late final TextEditingController _phoneController = TextEditingController(text: widget.profile.phone);
  late final TextEditingController _locationController = TextEditingController(text: widget.profile.location);
  late final TextEditingController _bioController = TextEditingController(text: widget.profile.bio);
  late final TextEditingController _photoUrlController = TextEditingController(text: widget.profile.photoUrl);

  late bool _allowPhoneContact = widget.profile.allowPhoneContact;
  late bool _allowEmailContact = widget.profile.allowEmailContact;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final updated = widget.profile.copyWith(
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      location: _locationController.text.trim(),
      bio: _bioController.text.trim(),
      photoUrl: _photoUrlController.text.trim(),
      allowPhoneContact: _allowPhoneContact,
      allowEmailContact: _allowEmailContact,
      updatedAt: DateTime.now(),
    );

    final error = await widget.onSave(updated);
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _errorMessage = error;
    });

    if (error == null) {
      Navigator.of(context).pop(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AppColors.error, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: Validators.fullName,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) => Validators.phone(v, required: false),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _locationController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Neighbourhood / Area',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? null : Validators.location(v),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _bioController,
                  maxLines: 3,
                  maxLength: AppConstants.maxNoteLength,
                  decoration: const InputDecoration(
                    labelText: 'Short bio (optional)',
                    hintText: 'Share what you enjoy teaching or helping with',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _photoUrlController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Profile image URL (optional)',
                    hintText: 'https://...',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                ),
                const SizedBox(height: 18),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Allow phone contact'),
                        subtitle: const Text('Let neighbours call regarding your listed skills'),
                        value: _allowPhoneContact,
                        onChanged: (value) => setState(() => _allowPhoneContact = value),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Allow email contact'),
                        subtitle: const Text('Let neighbours email regarding your listed skills'),
                        value: _allowEmailContact,
                        onChanged: (value) => setState(() => _allowEmailContact = value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
