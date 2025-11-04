import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../generated/l10n.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../shared/widgets/custom_text_field.dart';

class WorkOrdersPage extends ConsumerStatefulWidget {
  const WorkOrdersPage({super.key});

  @override
  ConsumerState<WorkOrdersPage> createState() => _WorkOrdersPageState();
}

class _WorkOrdersPageState extends ConsumerState<WorkOrdersPage>
    with TickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;
  
  String _selectedFilter = 'all';
  String _selectedSort = 'date';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    
    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(S.of(context).workOrders),
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              const Tab(text: 'الكل'),
              Tab(text: S.of(context).pending),
              Tab(text: S.of(context).inProgress),
              Tab(text: S.of(context).completed),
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
                hintText: S.of(context).search,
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
                  _buildWorkOrdersList('all'),
                  _buildWorkOrdersList('pending'),
                  _buildWorkOrdersList('in_progress'),
                  _buildWorkOrdersList('completed'),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showAddWorkOrderDialog,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildWorkOrdersList(String status) {
    final workOrders = _getWorkOrdersByStatus(status);
    
    if (workOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.work_off_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withAlpha((0.3 * 255).toInt()),
            ),
            const SizedBox(height: 16),
            Text(
              S.of(context).noData,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withAlpha((0.5 * 255).toInt()),
              ),
            ),
          ],
        ),
      );
    }
    
    return RefreshIndicator(
      onRefresh: () async {
        // Handle refresh
        await Future.delayed(const Duration(seconds: 1));
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: workOrders.length,
        itemBuilder: (context, index) {
          final workOrder = workOrders[index];
          return _WorkOrderCard(workOrder: workOrder);
        },
      ),
    );
  }

  List<WorkOrder> _getWorkOrdersByStatus(String status) {
    final allWorkOrders = [
      WorkOrder(
        id: 'WO-001',
        customerName: 'أحمد علي محمد',
        vehicleInfo: 'تويوتا كامري 2020 - أبيض',
        plateNumber: 'أ ب ج 1234',
        serviceType: 'صيانة دورية شاملة',
        status: 'in_progress',
        priority: 'medium',
        estimatedCost: 850.0,
        actualCost: 920.0,
        startDate: DateTime(2024, 1, 15),
        endDate: DateTime(2024, 1, 17),
        assignedTechnician: 'محمد أحمد',
        description: 'تغيير زيت المحرك وفلتر الهواء وفحص الفرامل',
      ),
      WorkOrder(
        id: 'WO-002',
        customerName: 'فاطمة محمد سالم',
        vehicleInfo: 'هوندا أكورد 2019 - أسود',
        plateNumber: 'د هـ و 5678',
        serviceType: 'إصلاح نظام الفرامل',
        status: 'pending',
        priority: 'high',
        estimatedCost: 1200.0,
        startDate: DateTime(2024, 1, 16),
        assignedTechnician: 'علي حسن',
        description: 'استبدال أقراص الفرامل الأمامية وتيل الفرامل',
      ),
      WorkOrder(
        id: 'WO-003',
        customerName: 'محمد سالم أحمد',
        vehicleInfo: 'نيسان التيما 2021 - فضي',
        plateNumber: 'ز ح ط 9012',
        serviceType: 'تغيير زيت وفلاتر',
        status: 'completed',
        priority: 'low',
        estimatedCost: 320.0,
        actualCost: 315.0,
        startDate: DateTime(2024, 1, 13),
        endDate: DateTime(2024, 1, 13),
        assignedTechnician: 'خالد عبدالله',
        description: 'تغيير زيت المحرك وفلتر الزيت وفلتر الهواء',
      ),
    ];

    if (status == 'all') return allWorkOrders;
    return allWorkOrders.where((wo) => wo.status == status).toList();
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفية أوامر العمل'),
        content: RadioGroup<String>(
          groupValue: _selectedFilter,
          onChanged: (value) {
            if (value == null) {
              return;
            }
            setState(() {
              _selectedFilter = value;
            });
            Navigator.pop(context);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const RadioListTile<String>(
                title: Text('الكل'),
                value: 'all',
              ),
              RadioListTile<String>(
                title: Text(S.of(context).high),
                value: 'high',
              ),
              RadioListTile<String>(
                title: Text(S.of(context).medium),
                value: 'medium',
              ),
              RadioListTile<String>(
                title: Text(S.of(context).low),
                value: 'low',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSortDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ترتيب أوامر العمل'),
        content: RadioGroup<String>(
          groupValue: _selectedSort,
          onChanged: (value) {
            if (value == null) {
              return;
            }
            setState(() {
              _selectedSort = value;
            });
            Navigator.pop(context);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: Text(S.of(context).date),
                value: 'date',
              ),
              RadioListTile<String>(
                title: Text(S.of(context).priority),
                value: 'priority',
              ),
              RadioListTile<String>(
                title: Text(S.of(context).customerName),
                value: 'customer',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddWorkOrderDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(S.of(context).newWorkOrder),
        content: const Text('سيتم إضافة نموذج إنشاء أمر عمل جديد هنا'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(S.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Handle create work order
            },
            child: Text(S.of(context).save),
          ),
        ],
      ),
    );
  }
}

class _WorkOrderCard extends StatelessWidget {
  final WorkOrder workOrder;

  const _WorkOrderCard({required this.workOrder});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Navigate to work order details
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withAlpha((0.1 * 255).toInt()),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      workOrder.id,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(workOrder.status).withAlpha((0.1 * 255).toInt()),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(context, workOrder.status),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _getStatusColor(workOrder.status),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Customer and Vehicle Info
              Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface.withAlpha((0.6 * 255).toInt()),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      workOrder.customerName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              Row(
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface.withAlpha((0.6 * 255).toInt()),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      workOrder.vehicleInfo,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              Row(
                children: [
                  Icon(
                    Icons.build_outlined,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface.withAlpha((0.6 * 255).toInt()),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      workOrder.serviceType,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Footer
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getPriorityColor(workOrder.priority).withAlpha((0.1 * 255).toInt()),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _getPriorityText(context, workOrder.priority),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: _getPriorityColor(workOrder.priority),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    workOrder.assignedTechnician,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withAlpha((0.7 * 255).toInt()),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${workOrder.estimatedCost.toStringAsFixed(0)} ر.س',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.blue;
      case 'in_progress':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(BuildContext context, String status) {
    switch (status) {
      case 'pending':
        return S.of(context).pending;
      case 'in_progress':
        return S.of(context).inProgress;
      case 'completed':
        return S.of(context).completed;
      case 'cancelled':
        return S.of(context).cancelled;
      default:
        return status;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getPriorityText(BuildContext context, String priority) {
    switch (priority) {
      case 'high':
        return S.of(context).high;
      case 'medium':
        return S.of(context).medium;
      case 'low':
        return S.of(context).low;
      default:
        return priority;
    }
  }
}

class WorkOrder {
  final String id;
  final String customerName;
  final String vehicleInfo;
  final String plateNumber;
  final String serviceType;
  final String status;
  final String priority;
  final double estimatedCost;
  final double? actualCost;
  final DateTime startDate;
  final DateTime? endDate;
  final String assignedTechnician;
  final String description;

  WorkOrder({
    required this.id,
    required this.customerName,
    required this.vehicleInfo,
    required this.plateNumber,
    required this.serviceType,
    required this.status,
    required this.priority,
    required this.estimatedCost,
    this.actualCost,
    required this.startDate,
    this.endDate,
    required this.assignedTechnician,
    required this.description,
  });
}
