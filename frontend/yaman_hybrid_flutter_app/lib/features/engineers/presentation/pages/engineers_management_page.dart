import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_dropdown.dart';

class EngineersManagementPage extends ConsumerStatefulWidget {
  const EngineersManagementPage({super.key});

  @override
  ConsumerState<EngineersManagementPage> createState() =>
      _EngineersManagementPageState();
}

class _EngineersManagementPageState extends ConsumerState<EngineersManagementPage> {
  final List<Map<String, dynamic>> _engineers = [
    {
      'id': 1,
      'name': 'أحمد محمد',
      'phone': '967701234567',
      'email': 'ahmed@workshop.com',
      'specialty': 'ميكانيكي',
      'status': 'متاح',
      'maxTasks': 5,
      'currentTasks': 2,
    },
    {
      'id': 2,
      'name': 'علي الحسن',
      'phone': '967702345678',
      'email': 'ali@workshop.com',
      'specialty': 'كهربائي',
      'status': 'مشغول',
      'maxTasks': 5,
      'currentTasks': 5,
    },
    {
      'id': 3,
      'name': 'محمود عبده',
      'phone': '967703456789',
      'email': 'mahmoud@workshop.com',
      'specialty': 'سمكري',
      'status': 'متاح',
      'maxTasks': 4,
      'currentTasks': 1,
    },
  ];

  final List<String> _specialties = ['ميكانيكي', 'كهربائي', 'سمكري', 'دهان', 'تنظيف'];
  final List<String> _statuses = ['متاح', 'مشغول', 'إجازة'];

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة المهندسين'),
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: AppTheme.primaryWhite,
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppTheme.primaryGreen,
          onPressed: () => _showAddEngineerDialog(),
          child: const Icon(Icons.add, color: AppTheme.primaryWhite),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'قائمة المهندسين والفنيين',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _engineers.length,
                  itemBuilder: (context, index) {
                    final engineer = _engineers[index];
                    return _buildEngineerCard(engineer, context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEngineerCard(Map<String, dynamic> engineer, BuildContext context) {
    Color statusColor = engineer['status'] == 'متاح'
        ? AppTheme.successGreen
        : engineer['status'] == 'مشغول'
            ? AppTheme.warningOrange
            : AppTheme.errorRed;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(
              color: statusColor,
              width: 4,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.2),
                              child: Text(
                                engineer['name'].substring(0, 2),
                                style: const TextStyle(
                                  color: AppTheme.primaryGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    engineer['name'],
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.darkGray,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          engineer['specialty'],
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.primaryGreen,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColor.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: statusColor,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              engineer['status'],
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: statusColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: AppTheme.infoBlue),
                        onPressed: () => _showEditEngineerDialog(engineer, context),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: AppTheme.errorRed),
                        onPressed: () => _showDeleteConfirmation(engineer),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: AppTheme.mediumGray.withValues(alpha: 0.3)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'البريد الإلكتروني',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppTheme.darkGray.withValues(alpha: 0.7),
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          engineer['email'],
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'رقم الهاتف',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppTheme.darkGray.withValues(alpha: 0.7),
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          engineer['phone'],
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'المهام الجارية',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppTheme.darkGray.withValues(alpha: 0.7),
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${engineer['currentTasks']}/${engineer['maxTasks']}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: engineer['currentTasks'] >= engineer['maxTasks']
                                    ? AppTheme.errorRed
                                    : AppTheme.successGreen,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: engineer['currentTasks'] / engineer['maxTasks'],
                  minHeight: 6,
                  backgroundColor: AppTheme.lightGray,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    engineer['currentTasks'] >= engineer['maxTasks']
                        ? AppTheme.errorRed
                        : AppTheme.successGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddEngineerDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final maxTasksController = TextEditingController(text: '5');
    String selectedSpecialty = _specialties.first;
    String selectedStatus = _statuses.first;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة مهندس جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: nameController,
                labelText: 'اسم المهندس',
                hintText: 'أدخل اسم المهندس',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: phoneController,
                labelText: 'رقم الهاتف',
                hintText: 'أدخل رقم الهاتف',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: emailController,
                labelText: 'البريد الإلكتروني',
                hintText: 'أدخل البريد الإلكتروني',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              CustomDropdown(
                labelText: 'التخصص',
                hintText: 'اختر التخصص',
                value: selectedSpecialty,
                items: _specialties,
                onChanged: (value) => selectedSpecialty = value!,
              ),
              const SizedBox(height: 12),
              CustomDropdown(
                labelText: 'الحالة',
                hintText: 'اختر الحالة',
                value: selectedStatus,
                items: _statuses,
                onChanged: (value) => selectedStatus = value!,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: maxTasksController,
                labelText: 'الحد الأقصى للمهام',
                hintText: 'أدخل الحد الأقصى',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
            ),
            onPressed: () {
              if (nameController.text.isNotEmpty && phoneController.text.isNotEmpty) {
                setState(() {
                  _engineers.add({
                    'id': _engineers.length + 1,
                    'name': nameController.text,
                    'phone': phoneController.text,
                    'email': emailController.text,
                    'specialty': selectedSpecialty,
                    'status': selectedStatus,
                    'maxTasks': int.tryParse(maxTasksController.text) ?? 5,
                    'currentTasks': 0,
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم إضافة المهندس بنجاح')),
                );
              }
            },
            child: const Text('إضافة', style: TextStyle(color: AppTheme.primaryWhite)),
          ),
        ],
      ),
    );
  }

  void _showEditEngineerDialog(Map<String, dynamic> engineer, BuildContext context) {
    final nameController = TextEditingController(text: engineer['name']);
    final phoneController = TextEditingController(text: engineer['phone']);
    final emailController = TextEditingController(text: engineer['email']);
    final maxTasksController = TextEditingController(text: engineer['maxTasks'].toString());
    String selectedSpecialty = engineer['specialty'];
    String selectedStatus = engineer['status'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل بيانات المهندس'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: nameController,
                labelText: 'اسم المهندس',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: phoneController,
                labelText: 'رقم الهاتف',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: emailController,
                labelText: 'البريد الإلكتروني',
              ),
              const SizedBox(height: 12),
              CustomDropdown(
                labelText: 'التخصص',
                hintText: 'اختر التخصص',
                value: selectedSpecialty,
                items: _specialties,
                onChanged: (value) => selectedSpecialty = value!,
              ),
              const SizedBox(height: 12),
              CustomDropdown(
                labelText: 'الحالة',
                hintText: 'اختر الحالة',
                value: selectedStatus,
                items: _statuses,
                onChanged: (value) => selectedStatus = value!,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: maxTasksController,
                labelText: 'الحد الأقصى للمهام',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
            ),
            onPressed: () {
              setState(() {
                engineer['name'] = nameController.text;
                engineer['phone'] = phoneController.text;
                engineer['email'] = emailController.text;
                engineer['specialty'] = selectedSpecialty;
                engineer['status'] = selectedStatus;
                engineer['maxTasks'] = int.tryParse(maxTasksController.text) ?? 5;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تحديث البيانات بنجاح')),
              );
            },
            child: const Text('حفظ', style: TextStyle(color: AppTheme.primaryWhite)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> engineer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المهندس'),
        content: Text('هل أنت متأكد من حذف "${engineer['name']}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
            ),
            onPressed: () {
              setState(() {
                _engineers.removeWhere((e) => e['id'] == engineer['id']);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حذف المهندس بنجاح')),
              );
            },
            child: const Text('حذف', style: TextStyle(color: AppTheme.primaryWhite)),
          ),
        ],
      ),
    );
  }
}
