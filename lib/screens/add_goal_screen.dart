import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../providers/savings_goal_provider.dart';
import '../models/savings_goal.dart';
import '../constants/app_constants.dart';
import '../utils/app_utils.dart';

class AddGoalScreen extends StatefulWidget {
  final SavingsGoal? goal;

  const AddGoalScreen({super.key, this.goal});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _currentAmountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _uuid = const Uuid();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 30));
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    if (widget.goal != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final goal = widget.goal!;
    _nameController.text = goal.name;
    _targetAmountController.text = goal.targetAmount.toString();
    _currentAmountController.text = goal.currentAmount.toString();
    _descriptionController.text = goal.description;
    _selectedDate = goal.targetDate;
    _isActive = goal.isActive;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.goal != null ? AppStrings.editGoal : AppStrings.addGoal,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          if (widget.goal != null)
            IconButton(
              onPressed: _deleteGoal,
              icon: const Icon(Icons.delete),
              color: AppColors.error,
            ),
        ],
      ),
      body: Consumer<SavingsGoalProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildNameField(),
                          const SizedBox(height: AppConstants.largePadding),
                          _buildTargetAmountField(),
                          const SizedBox(height: AppConstants.largePadding),
                          _buildCurrentAmountField(),
                          const SizedBox(height: AppConstants.largePadding),
                          _buildTargetDateField(),
                          const SizedBox(height: AppConstants.largePadding),
                          _buildDescriptionField(),
                          const SizedBox(height: AppConstants.largePadding),
                          _buildActiveToggle(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.largePadding),
                  _buildSaveButton(provider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.goalName,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: 'Enter goal name',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            filled: true,
            fillColor: AppColors.background,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a goal name';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTargetAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.targetAmount,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        TextFormField(
          controller: _targetAmountController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: '0.00',
            prefixText: '\$ ',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            filled: true,
            fillColor: AppColors.background,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a target amount';
            }
            final amount = double.tryParse(value);
            if (amount == null || amount <= 0) {
              return 'Please enter a valid amount';
            }
            return null;
          },
          onChanged: (value) {
            // Update current amount if it's empty or 0
            if (_currentAmountController.text.isEmpty || 
                double.tryParse(_currentAmountController.text) == 0) {
              _currentAmountController.text = '0.00';
            }
          },
        ),
      ],
    );
  }

  Widget _buildCurrentAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.currentAmount,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        TextFormField(
          controller: _currentAmountController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: '0.00',
            prefixText: '\$ ',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            filled: true,
            fillColor: AppColors.background,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter current amount';
            }
            final amount = double.tryParse(value);
            if (amount == null || amount < 0) {
              return 'Please enter a valid amount';
            }
            final targetAmount = double.tryParse(_targetAmountController.text) ?? 0;
            if (amount > targetAmount) {
              return 'Current amount cannot exceed target amount';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTargetDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.targetDate,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        InkWell(
          onTap: _selectDate,
          child: Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.textTertiary.withOpacity(0.3),
              ),
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              color: AppColors.background,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppUtils.formatDate(_selectedDate),
                  style: GoogleFonts.poppins(
                    color: AppColors.textPrimary,
                  ),
                ),
                const Icon(Icons.calendar_today),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.description,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            hintText: 'Enter description (optional)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            filled: true,
            fillColor: AppColors.background,
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildActiveToggle() {
    return SwitchListTile(
      title: Text(
        'Active Goal',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        'Inactive goals won\'t appear in your main overview',
        style: GoogleFonts.poppins(
          color: AppColors.textSecondary,
        ),
      ),
      value: _isActive,
      onChanged: (value) {
        setState(() {
          _isActive = value;
        });
      },
      activeColor: AppColors.primary,
    );
  }

  Widget _buildSaveButton(SavingsGoalProvider provider) {
    return ElevatedButton(
      onPressed: provider.isLoading ? null : _saveGoal,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
      child: provider.isLoading
          ? const CircularProgressIndicator(color: Colors.white)
          : Text(
              AppStrings.save,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveGoal() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final goal = SavingsGoal(
      id: widget.goal?.id ?? _uuid.v4(),
      name: _nameController.text.trim(),
      targetAmount: double.parse(_targetAmountController.text),
      currentAmount: double.parse(_currentAmountController.text),
      targetDate: _selectedDate,
      description: _descriptionController.text.trim(),
      createdAt: widget.goal?.createdAt ?? DateTime.now(),
      isActive: _isActive,
    );

    try {
      if (widget.goal != null) {
        await context.read<SavingsGoalProvider>().updateGoal(goal);
      } else {
        await context.read<SavingsGoalProvider>().addGoal(goal);
      }
      
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _deleteGoal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Goal'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && widget.goal != null) {
      await context.read<SavingsGoalProvider>().deleteGoal(widget.goal!.id);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }
}
