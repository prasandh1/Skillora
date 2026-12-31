import 'package:material_ui/material_ui.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../constants/skill_categories.dart';
import '../../models/skill.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

typedef SaveSkillCallback = Future<String?> Function(Skill skill);

class AddEditSkillScreen extends StatefulWidget {
  const AddEditSkillScreen({
    super.key,
    required this.providerId,
    required this.providerName,
    this.providerPhone = '',
    this.providerEmail = '',
    this.initialAllowPhone = true,
    this.initialAllowEmail = true,
    this.initialLocation = '',
    this.existingSkill,
    required this.onSave,
    this.showBackButton = false,
  });

  final String providerId;
  final String providerName;
  final String providerPhone;
  final String providerEmail;
  final bool initialAllowPhone;
  final bool initialAllowEmail;
  final String initialLocation;
  final Skill? existingSkill;
  final SaveSkillCallback onSave;
  final bool showBackButton;

  bool get isEditing => existingSkill != null;

  @override
  State<AddEditSkillScreen> createState() => _AddEditSkillScreenState();
}

class _AddEditSkillScreenState extends State<AddEditSkillScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.existingSkill?.name ?? '',
  );
  late final TextEditingController _descriptionController = TextEditingController(
    text: widget.existingSkill?.description ?? '',
  );
  late final TextEditingController _experienceController = TextEditingController(
    text: (widget.existingSkill?.experienceYears ?? 1).toString(),
  );
  late final TextEditingController _locationController = TextEditingController(
    text: widget.existingSkill?.location ?? widget.initialLocation,
  );

  late String _selectedCategory =
      widget.existingSkill?.category ?? SkillCategories.names.first;
  late String _selectedAvailability =
      widget.existingSkill?.availability ?? AppConstants.availabilityOptions.first;
  late bool _allowPhoneContact =
      widget.existingSkill?.allowPhoneContact ?? widget.initialAllowPhone;
  late bool _allowEmailContact =
      widget.existingSkill?.allowEmailContact ?? widget.initialAllowEmail;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _experienceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final now = DateTime.now();
    final base = widget.existingSkill;
    final skill = base != null
        ? base.copyWith(
            name: _nameController.text.trim(),
            category: _selectedCategory,
            description: _descriptionController.text.trim(),
            allowPhoneContact: _allowPhoneContact,
            allowEmailContact: _allowEmailContact,
            experienceYears: int.parse(_experienceController.text.trim()),
            availability: _selectedAvailability,
            location: _locationController.text.trim(),
            updatedAt: now,
          )
        : Skill(
            id: '',
            name: _nameController.text.trim(),
            category: _selectedCategory,
            description: _descriptionController.text.trim(),
            providerId: widget.providerId,
            providerName: widget.providerName,
            providerPhone: widget.providerPhone,
            providerEmail: widget.providerEmail,
            allowPhoneContact: _allowPhoneContact,
            allowEmailContact: _allowEmailContact,
            experienceYears: int.parse(_experienceController.text.trim()),
            availability: _selectedAvailability,
            location: _locationController.text.trim(),
            createdAt: now,
            updatedAt: now,
          );

    final error = await widget.onSave(skill);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _errorMessage = error;
    });

    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Skill updated successfully.'
                : 'Skill published to the community directory!',
          ),
        ),
      );
      if (widget.isEditing || widget.showBackButton) {
        Navigator.of(context).pop(skill);
      } else {
        _formKey.currentState?.reset();
        _nameController.clear();
        _descriptionController.clear();
        _experienceController.text = '1';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Skill' : 'Add Skill'),
        automaticallyImplyLeading: widget.isEditing || widget.showBackButton,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.pagePadding,
            12,
            AppConstants.pagePadding,
            28,
          ),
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
                CustomTextField(
                  controller: _nameController,
                  label: 'Skill name',
                  hint: 'e.g., Home Plumbing Repair or Python Tutoring',
                  prefixIcon: Icons.handyman_outlined,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => Validators.title(v, label: 'Skill name'),
                ),
                const SizedBox(height: 14),
                Text(
                  'Category',
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: SkillCategories.all.map((category) {
                    return ChoiceChip(
                      label: Text(category.name),
                      avatar: Icon(category.icon, size: 16, color: category.color),
                      selected: _selectedCategory == category.name,
                      onSelected: (_) => setState(() => _selectedCategory = category.name),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'Describe what help or lessons you can offer',
                  maxLines: 4,
                  maxLength: AppConstants.maxDescriptionLength,
                  validator: Validators.description,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _experienceController,
                        label: 'Years of experience',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.workspace_premium_outlined,
                        validator: Validators.experienceYears,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: _locationController,
                        label: 'Neighbourhood',
                        hint: 'e.g., Gandhipuram',
                        prefixIcon: Icons.location_on_outlined,
                        textCapitalization: TextCapitalization.words,
                        validator: Validators.location,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Availability',
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.availabilityOptions.map((option) {
                    return ChoiceChip(
                      label: Text(option),
                      selected: _selectedAvailability == option,
                      onSelected: (_) => setState(() => _selectedAvailability = option),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Show phone contact option'),
                        subtitle: const Text('Neighbours can call you directly with consent'),
                        value: _allowPhoneContact,
                        onChanged: (value) => setState(() => _allowPhoneContact = value),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Show email contact option'),
                        subtitle: const Text('Neighbours can send you an email inquiry'),
                        value: _allowEmailContact,
                        onChanged: (value) => setState(() => _allowEmailContact = value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                CustomButton(
                  label: widget.isEditing ? 'Save Changes' : 'Publish Skill',
                  icon: widget.isEditing ? Icons.save_outlined : Icons.check_circle_outline_rounded,
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
