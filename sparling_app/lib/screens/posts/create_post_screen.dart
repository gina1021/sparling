import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/posts_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _partnerController = TextEditingController();
  final _durationController = TextEditingController();
  final _locationController = TextEditingController();
  
  String? _selectedLevel;
  String? _selectedWeightClass;
  String? _selectedDurationUnit = 'Hours';
  String? _selectedTime;
  String? _selectedWhen = 'This weekend';
  
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _partnerController.dispose();
    _durationController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _createPost() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final postData = {
      'title': _titleController.text.trim(),
      'content': _contentController.text.trim().isNotEmpty 
          ? _contentController.text.trim() 
          : null,
      'weight_class': _selectedWeightClass,
      'level': _selectedLevel,
      'location_code': _locationController.text.trim().isNotEmpty 
          ? _locationController.text.trim() 
          : null,
      'time': DateTime.now().toIso8601String(),
    };

    final postsProvider = Provider.of<PostsProvider>(context, listen: false);
    final success = await postsProvider.createPost(postData);

    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post created successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(postsProvider.error ?? 'Failed to create post'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showTimePicker() {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    ).then((time) {
      if (time != null) {
        setState(() {
          _selectedTime = '${time.hour.toString().padLeft(2, '0')} : ${time.minute.toString().padLeft(2, '0')}';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('New sparring post'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Time picker
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Time',
                          style: AppTextStyles.headline4,
                        ),
                        const SizedBox(height: AppSizes.md),
                        InkWell(
                          onTap: _showTimePicker,
                          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                          child: Container(
                            padding: const EdgeInsets.all(AppSizes.md),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: AppSizes.sm),
                                Text(
                                  _selectedTime ?? '07 : 00',
                                  style: AppTextStyles.headline3.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                                const Spacer(),
                                const Icon(Icons.arrow_drop_down),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: AppSizes.lg),
                
                // Title field
                CustomTextField(
                  controller: _titleController,
                  labelText: 'Title *',
                  prefixIcon: Icons.title,
                  validator: Validators.validatePostTitle,
                  textInputAction: TextInputAction.next,
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // Content field
                CustomTextField(
                  controller: _contentController,
                  labelText: 'Description',
                  prefixIcon: Icons.description,
                  maxLines: 3,
                  validator: Validators.validatePostContent,
                  textInputAction: TextInputAction.next,
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // Partner field
                CustomTextField(
                  controller: _partnerController,
                  labelText: 'Boxing Partner',
                  prefixIcon: Icons.person,
                  validator: Validators.validatePartnerName,
                  textInputAction: TextInputAction.next,
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // Level dropdown
                CustomDropdownField<String>(
                  labelText: 'Skill Level',
                  value: _selectedLevel,
                  items: AppConstants.levels,
                  itemToString: (item) => item.toUpperCase(),
                  onChanged: (value) {
                    setState(() {
                      _selectedLevel = value;
                    });
                  },
                  validator: Validators.validateLevel,
                  prefixIcon: Icons.star,
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // Weight class dropdown
                CustomDropdownField<String>(
                  labelText: 'Weight Class',
                  value: _selectedWeightClass,
                  items: AppConstants.weightClasses,
                  itemToString: (item) => item.replaceAll('_', ' ').toUpperCase(),
                  onChanged: (value) {
                    setState(() {
                      _selectedWeightClass = value;
                    });
                  },
                  validator: Validators.validateWeightClass,
                  prefixIcon: Icons.fitness_center,
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // When selection
                Text(
                  'When',
                  style: AppTextStyles.headline4,
                ),
                const SizedBox(height: AppSizes.sm),
                Row(
                  children: [
                    Expanded(
                      child: _buildSelectionChip(
                        label: 'This weekend',
                        isSelected: _selectedWhen == 'This weekend',
                        onTap: () {
                          setState(() {
                            _selectedWhen = 'This weekend';
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: _buildSelectionChip(
                        label: 'Location',
                        isSelected: _selectedWhen == 'Location',
                        onTap: () {
                          setState(() {
                            _selectedWhen = 'Location';
                          });
                        },
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // Duration field
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: CustomTextField(
                        controller: _durationController,
                        labelText: 'Duration',
                        prefixIcon: Icons.timer,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: Validators.validateDuration,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: CustomDropdownField<String>(
                        labelText: '',
                        value: _selectedDurationUnit,
                        items: AppConstants.durationUnits,
                        itemToString: (item) => item,
                        onChanged: (value) {
                          setState(() {
                            _selectedDurationUnit = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: AppSizes.lg),
                
                // Add icon section
                Text(
                  'Add icon',
                  style: AppTextStyles.headline4,
                ),
                const SizedBox(height: AppSizes.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildIconButton(Icons.person),
                    _buildIconButton(Icons.people),
                    _buildIconButton(Icons.location_on),
                    _buildIconButton(Icons.access_time),
                  ],
                ),
                
                const SizedBox(height: AppSizes.xxl),
                
                // Create post button
                CustomButton(
                  onPressed: _isLoading ? null : _createPost,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.textLight),
                          ),
                        )
                      : const Text('Post sparring'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        child: Text(
          label,
          style: AppTextStyles.body1.copyWith(
            color: isSelected ? AppColors.textLight : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: IconButton(
        onPressed: () {
          // TODO: Handle icon selection
        },
        icon: Icon(
          icon,
          color: AppColors.textLight,
          size: 24,
        ),
      ),
    );
  }
}
