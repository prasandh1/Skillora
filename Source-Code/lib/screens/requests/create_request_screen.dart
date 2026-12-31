import 'package:material_ui/material_ui.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../constants/skill_categories.dart';
import '../../models/community_request.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

typedef CreateRequestCallback = Future<String?> Function(CommunityRequest request);

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({
    super.key,
    required this.authorId,
    required this.authorName,
    this.initialLocation = '',
    required this.onSubmit,
  });

  final String authorId;
  final String authorName;
  final String initialLocation;
  final CreateRequestCallback onSubmit;

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final TextEditingController _locationController = TextEditingController(
    text: widget.initialLocation,
  );

  String _selectedCategory = SkillCategories.names.first;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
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
    final request = CommunityRequest(
      id: '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      location: _locationController.text.trim(),
      authorId: widget.authorId,
      authorName: widget.authorName,
      status: RequestStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    final error = await widget.onSubmit(request);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _errorMessage = error;
    });

    if (error == null) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New Community Request')),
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
                CustomTextField(
                  controller: _titleController,
                  label: 'Request title',
                  hint: 'e.g., Need help fixing a leaking kitchen tap',
                  prefixIcon: Icons.title_rounded,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (v) => Validators.title(v, label: 'Request title'),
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
                  hint: 'Explain what help or skill you are looking for',
                  maxLines: 4,
                  maxLength: AppConstants.maxDescriptionLength,
                  validator: Validators.description,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _locationController,
                  label: 'Neighbourhood / Area',
                  hint: 'e.g., Peelamedu',
                  prefixIcon: Icons.location_on_outlined,
                  textCapitalization: TextCapitalization.words,
                  validator: Validators.location,
                ),
                const SizedBox(height: 22),
                CustomButton(
                  label: 'Submit Request',
                  icon: Icons.send_rounded,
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
