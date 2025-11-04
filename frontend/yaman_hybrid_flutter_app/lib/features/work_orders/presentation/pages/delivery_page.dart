import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:signature/signature.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../shared/widgets/custom_text_field.dart';

class DeliveryPage extends ConsumerStatefulWidget {
  const DeliveryPage({super.key});

  @override
  ConsumerState<DeliveryPage> createState() => _DeliveryPageState();
}

class _DeliveryPageState extends ConsumerState<DeliveryPage>
    with TickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _customerNotesController = TextEditingController();
  final _feedbackController = TextEditingController();
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  late TabController _tabController;
  String _selectedFilter = 'all';
  String _selectedSort = 'date';

  bool _acceptTerms = false;
  bool _isSubmitting = false;
  int? _selectedRating;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _customerNotesController.dispose();
    _feedbackController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تسليم المركبات'),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'جاهزة للتسليم'),
              Tab(text: 'مُسلمة'),
              Tab(text: 'مؤجلة'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _showFilterDialog,
            ),
            IconButton(
              icon: const Icon(Icons.sort),
              onPressed: _showSortDialog,
            ),
          ],
        ),
        body: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: CustomTextField(
                controller: _searchController,
                hintText: 'البحث في أوامر التسليم...',
                prefixIcon: Icons.search,
                onChanged: (value) {
                  // Handle search
                },
              ),
            ),

            // Work Orders List
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildDeliveryList('ready_for_delivery'),
                  _buildDeliveryList('delivered'),
                  _buildDeliveryList('postponed'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryList(String status) {
    // Mock data - in real app, this would come from provider
    final mockDeliveries = _getMockDeliveries(status);

    if (mockDeliveries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delivery_dining,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد مركبات جاهزة للتسليم',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: mockDeliveries.length,
      itemBuilder: (context, index) {
        final delivery = mockDeliveries[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: _getDeliveryStatusColor(delivery['status']),
              child: Icon(
                _getDeliveryStatusIcon(delivery['status']),
                color: Colors.white,
              ),
            ),
            title: Text('أمر العمل: ${delivery['work_order_number']}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('العميل: ${delivery['customer_name']}'),
                Text(
                  'المركبة: ${delivery['vehicle_info']}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  'موعد التسليم: ${DateFormat('yyyy/MM/dd HH:mm').format(delivery['delivery_date'])}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Delivery Details
                    _buildDeliveryDetails(delivery),

                    const SizedBox(height: 16),

                    // Action Buttons
                    _buildDeliveryActions(delivery),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDeliveryDetails(Map<String, dynamic> delivery) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تفاصيل التسليم',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildDetailItem('إجمالي التكلفة', '${delivery['total_cost']} ريال'),
            ),
            Expanded(
              child: _buildDetailItem('رقم الهاتف', delivery['customer_phone']),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildDetailItem('العنوان', delivery['customer_address']),
        if (delivery['special_instructions']?.isNotEmpty ?? false) ...[
          const SizedBox(height: 8),
          _buildDetailItem('تعليمات خاصة', delivery['special_instructions']),
        ],
        const SizedBox(height: 16),
        Text(
          'الخدمات المكتملة',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...delivery['services'].map<Widget>((service) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(service)),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDeliveryActions(Map<String, dynamic> delivery) {
    final status = delivery['status'];

    if (status == 'ready_for_delivery') {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _notifyCustomer(delivery),
                  icon: const Icon(Icons.notifications),
                  label: const Text('إشعار العميل'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _postponeDelivery(delivery),
                  icon: const Icon(Icons.schedule),
                  label: const Text('تأجيل'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _startDeliveryProcess(delivery),
              icon: const Icon(Icons.delivery_dining),
              label: const Text('بدء عملية التسليم'),
            ),
          ),
        ],
      );
    } else if (status == 'in_delivery_process') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _completeDelivery(delivery),
          icon: const Icon(Icons.check_circle),
          label: const Text('إكمال التسليم'),
        ),
      );
    } else if (status == 'delivered') {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _viewDeliveryReceipt(delivery),
              icon: const Icon(Icons.receipt),
              label: const Text('عرض الإيصال'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _sendFeedbackRequest(delivery),
              icon: const Icon(Icons.feedback),
              label: const Text('طلب تقييم'),
            ),
          ),
        ],
      );
    } else {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _rescheduleDelivery(delivery),
              icon: const Icon(Icons.calendar_today),
              label: const Text('إعادة جدولة'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _startDeliveryProcess(delivery),
              icon: const Icon(Icons.play_arrow),
              label: const Text('بدء التسليم'),
            ),
          ),
        ],
      );
    }
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _showDeliveryDialog(Map<String, dynamic> delivery) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('تسليم المركبة - ${delivery['work_order_number']}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Customer Information
                Text(
                  'معلومات العميل',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('الاسم: ${delivery['customer_name']}'),
                Text('الهاتف: ${delivery['customer_phone']}'),
                Text('العنوان: ${delivery['customer_address']}'),
                const SizedBox(height: 16),

                // Vehicle Information
                Text(
                  'معلومات المركبة',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('المركبة: ${delivery['vehicle_info']}'),
                Text('إجمالي التكلفة: ${delivery['total_cost']} ريال'),
                const SizedBox(height: 16),

                // Customer Notes
                CustomTextField(
                  controller: _customerNotesController,
                  labelText: 'ملاحظات العميل',
                  hintText: 'أي ملاحظات من العميل...',
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                // Terms and Conditions
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الشروط والأحكام',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '• أقر بأنني استلمت المركبة بحالة جيدة\n'
                        '• أقر بأن جميع الإصلاحات تمت بكفاءة\n'
                        '• أوافق على الضمان المقدم من الورشة\n'
                        '• أتعهد بدفع المبلغ المستحق',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Checkbox(
                            value: _acceptTerms,
                            onChanged: (value) {
                              setState(() {
                                _acceptTerms = value ?? false;
                              });
                            },
                          ),
                          const Expanded(
                            child: Text(
                              'أوافق على جميع الشروط والأحكام',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Signature
                Text(
                  'توقيع العميل',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Signature(
                      controller: _signatureController,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          _signatureController.clear();
                        },
                        child: const Text('مسح التوقيع'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Customer Feedback
                Text(
                  'تقييم الخدمة',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedRating = index + 1;
                        });
                      },
                      icon: Icon(
                        index < (_selectedRating ?? 0) ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _feedbackController,
                  labelText: 'ملاحظات إضافية (اختياري)',
                  hintText: 'شاركنا برأيك في الخدمة...',
                  maxLines: 2,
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
              onPressed: _isSubmitting || !_acceptTerms || _signatureController.isEmpty
                  ? null
                  : () => _submitDelivery(delivery, context),
              child: _isSubmitting
                  ? const CircularProgressIndicator()
                  : const Text('إكمال التسليم'),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getMockDeliveries(String status) {
    final allDeliveries = [
      {
        'id': 1,
        'work_order_number': 'WO-2024-001',
        'customer_name': 'أحمد محمد',
        'customer_phone': '+967-1-234567',
        'customer_address': 'صنعاء، شارع الزبيري',
        'vehicle_info': 'تويوتا كامري 2020',
        'status': 'ready_for_delivery',
        'delivery_date': DateTime.now().add(const Duration(hours: 2)),
        'total_cost': 23000,
        'special_instructions': 'يرجى الاتصال قبل الوصول',
        'services': ['تغيير زيت المحرك', 'فحص الفرامل'],
      },
      {
        'id': 2,
        'work_order_number': 'WO-2024-002',
        'customer_name': 'فاطمة علي',
        'customer_phone': '+967-1-345678',
        'customer_address': 'صنعاء، شارع تعز',
        'vehicle_info': 'هوندا سيفيك 2019',
        'status': 'delivered',
        'delivery_date': DateTime.now().subtract(const Duration(hours: 3)),
        'total_cost': 12000,
        'special_instructions': '',
        'services': ['تغيير شمعات الإشعال'],
      },
      {
        'id': 3,
        'work_order_number': 'WO-2024-003',
        'customer_name': 'خالد يوسف',
        'customer_phone': '+967-1-456789',
        'customer_address': 'صنعاء، شارع صلاح الدين',
        'vehicle_info': 'نيسان التيما 2018',
        'status': 'postponed',
        'delivery_date': DateTime.now().add(const Duration(days: 1)),
        'total_cost': 35000,
        'special_instructions': 'العميل طلب التأجيل ليوم غد',
        'services': ['إصلاح نظام التكييف', 'تغيير فلتر الهواء', 'فحص البطارية'],
      },
    ];

    if (status == 'all') return allDeliveries;
    return allDeliveries.where((delivery) => delivery['status'] == status).toList();
  }

  Color _getDeliveryStatusColor(String status) {
    switch (status) {
      case 'ready_for_delivery':
        return Colors.green;
      case 'in_delivery_process':
        return Colors.blue;
      case 'delivered':
        return Colors.purple;
      case 'postponed':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getDeliveryStatusIcon(String status) {
    switch (status) {
      case 'ready_for_delivery':
        return Icons.local_shipping;
      case 'in_delivery_process':
        return Icons.delivery_dining;
      case 'delivered':
        return Icons.check_circle;
      case 'postponed':
        return Icons.schedule;
      default:
        return Icons.assignment;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفية التسليمات'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedFilter,
              decoration: const InputDecoration(labelText: 'نوع التصفية'),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('الكل')),
                DropdownMenuItem(value: 'urgent', child: Text('عاجلة')),
                DropdownMenuItem(value: 'high_value', child: Text('قيمة عالية')),
                DropdownMenuItem(value: 'vip', child: Text('عملاء VIP')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedFilter = value!;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('تطبيق'),
          ),
        ],
      ),
    );
  }

  void _showSortDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ترتيب التسليمات'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedSort,
              decoration: const InputDecoration(labelText: 'طريقة الترتيب'),
              items: const [
                DropdownMenuItem(value: 'date', child: Text('بالتاريخ')),
                DropdownMenuItem(value: 'priority', child: Text('بالأولوية')),
                DropdownMenuItem(value: 'value', child: Text('بالقيمة')),
                DropdownMenuItem(value: 'distance', child: Text('بالمسافة')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedSort = value!;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('تطبيق'),
          ),
        ],
      ),
    );
  }

  void _notifyCustomer(Map<String, dynamic> delivery) {
    // TODO: Implement customer notification
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إرسال إشعار للعميل')),
    );
  }

  void _postponeDelivery(Map<String, dynamic> delivery) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأجيل التسليم'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('اختر سبب التأجيل:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'سبب التأجيل',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'customer_request', child: Text('طلب العميل')),
                DropdownMenuItem(value: 'additional_work', child: Text('عمل إضافي مطلوب')),
                DropdownMenuItem(value: 'parts_delay', child: Text('تأخير في القطع')),
                DropdownMenuItem(value: 'other', child: Text('أخرى')),
              ],
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'تاريخ التسليم الجديد',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: () {
                // TODO: Show date picker
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement postponement API call
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تأجيل التسليم')),
              );
            },
            child: const Text('تأجيل'),
          ),
        ],
      ),
    );
  }

  void _startDeliveryProcess(Map<String, dynamic> delivery) {
    // TODO: Update delivery status
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم بدء عملية التسليم')),
    );
  }

  void _completeDelivery(Map<String, dynamic> delivery) {
    _showDeliveryDialog(delivery);
  }

  Future<void> _submitDelivery(Map<String, dynamic> delivery, BuildContext dialogContext) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      // TODO: Submit delivery data to backend
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        Navigator.pop(dialogContext); // Close dialog
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم إكمال التسليم بنجاح!')),
          );
        }

        // Reset form
        _signatureController.clear();
        _customerNotesController.clear();
        _feedbackController.clear();
        _acceptTerms = false;
        _selectedRating = null;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في إكمال التسليم: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _viewDeliveryReceipt(Map<String, dynamic> delivery) {
    // TODO: Navigate to receipt view
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('عرض إيصال التسليم')),
    );
  }

  void _sendFeedbackRequest(Map<String, dynamic> delivery) {
    // TODO: Send feedback request
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إرسال طلب التقييم')),
    );
  }

  void _rescheduleDelivery(Map<String, dynamic> delivery) {
    // TODO: Show reschedule dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('إعادة جدولة التسليم')),
    );
  }
}