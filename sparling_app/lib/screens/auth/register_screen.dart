import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _heightController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String? _selectedWeightClass;
  String? _selectedLevel;
  String? _selectedSex;
  
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _heightController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final userData = {
      'username': _usernameController.text.trim(),
      'password': _passwordController.text,
      'weight_class': _selectedWeightClass,
      'height': _heightController.text.isNotEmpty 
          ? double.tryParse(_heightController.text) 
          : null,
      'sex': _selectedSex,
      'location_code': _locationController.text.trim().isNotEmpty 
          ? _locationController.text.trim() 
          : null,
      'level': _selectedLevel,
      'description': _descriptionController.text.trim().isNotEmpty 
          ? _descriptionController.text.trim() 
          : null,
    };

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.register(userData);

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        if (success) {
          Navigator.of(context).pushReplacementNamed('/home');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(authProvider.error ?? 'Registration failed'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).pop();
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sign Up'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _navigateToLogin,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo and title
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.sports_martial_arts,
                          size: 40,
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: AppSizes.md),
                      Text(
                        'Join BoxingBuddy',
                        style: AppTextStyles.headline2.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        'Create your account to start connecting',
                        style: AppTextStyles.body1.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: AppSizes.xxl),
                
                // Username field
                CustomTextField(
                  controller: _usernameController,
                  labelText: 'Username *',
                  prefixIcon: Icons.person,
                  validator: Validators.validateUsername,
                  textInputAction: TextInputAction.next,
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // Password field
                CustomTextField(
                  controller: _passwordController,
                  labelText: 'Password *',
                  prefixIcon: Icons.lock,
                  obscureText: !_isPasswordVisible,
                  validator: Validators.validatePassword,
                  textInputAction: TextInputAction.next,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // Confirm password field
                CustomTextField(
                  controller: _confirmPasswordController,
                  labelText: 'Confirm Password *',
                  prefixIcon: Icons.lock,
                  obscureText: !_isConfirmPasswordVisible,
                  validator: _validateConfirmPassword,
                  textInputAction: TextInputAction.next,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      setState(() {
                        _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                      });
                    },
                  ),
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
                
                // Sex dropdown
                CustomDropdownField<String>(
                  labelText: 'Sex',
                  value: _selectedSex,
                  items: AppConstants.sexOptions,
                  itemToString: (item) => item.toUpperCase(),
                  onChanged: (value) {
                    setState(() {
                      _selectedSex = value;
                    });
                  },
                  validator: Validators.validateSex,
                  prefixIcon: Icons.person_outline,
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // Height field
                CustomTextField(
                  controller: _heightController,
                  labelText: 'Height (cm)',
                  prefixIcon: Icons.height,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                  validator: Validators.validateHeight,
                  textInputAction: TextInputAction.next,
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // Location field
                CustomTextField(
                  controller: _locationController,
                  labelText: 'Location',
                  prefixIcon: Icons.location_on,
                  validator: Validators.validateLocationCode,
                  textInputAction: TextInputAction.next,
                ),
                
                const SizedBox(height: AppSizes.md),
                
                // Description field
                CustomTextField(
                  controller: _descriptionController,
                  labelText: 'Description',
                  prefixIcon: Icons.description,
                  maxLines: 3,
                  validator: Validators.validateDescription,
                  textInputAction: TextInputAction.done,
                ),
                
                const SizedBox(height: AppSizes.xl),
                
                // Register button
                CustomButton(
                  onPressed: _isLoading ? null : _register,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.textLight),
                          ),
                        )
                      : const Text('Join Now'),
                ),
                
                const SizedBox(height: AppSizes.lg),
                
                // Login prompt
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: AppTextStyles.body1.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: _navigateToLogin,
                      child: Text(
                        'Log in',
                        style: AppTextStyles.body1.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
