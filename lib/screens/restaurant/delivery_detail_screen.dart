// Create this as lib/screens/restaurant/delivery_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/delivery_request.dart';
import '../../blocs/delivery/delivery_bloc.dart';
import '../../theme_provider.dart';

class DeliveryDetailScreen extends StatelessWidget {
  final DeliveryRequest delivery;

  const DeliveryDetailScreen({
    super.key,
    required this.delivery,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${delivery.orderNumber}'),
        actions: [
          // Copy order number
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: delivery.orderNumber));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Order number ${delivery.orderNumber} copied!')),
              );
            },
            tooltip: 'Copy Order Number',
          ),
          // Theme toggle
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return IconButton(
                onPressed: themeProvider.toggleTheme,
                icon: Icon(
                  themeProvider.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: themeProvider.isDarkMode ? Colors.amber.shade300 : Colors.indigo.shade600,
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Header with QR Code
            _buildOrderHeader(context),
            
            const SizedBox(height: 24),
            
            // Status Section
            _buildStatusSection(context),
            
            const SizedBox(height: 24),
            
            // Customer Information
            _buildCustomerSection(context),
            
            const SizedBox(height: 24),
            
            // Delivery Information
            _buildDeliverySection(context),
            
            const SizedBox(height: 24),
            
            // Order Items (if available)
            if (delivery.items.isNotEmpty) ...[
              _buildOrderItemsSection(context),
              const SizedBox(height: 24),
            ],
            
            // Notes Section
            _buildNotesSection(context),
            
            const SizedBox(height: 24),
            
            // Timeline
            _buildTimelineSection(context),
            
            const SizedBox(height: 32),
            
            // Action Buttons
            _buildActionButtons(context),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderHeader(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // QR Code
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: QrImageView(
                data: delivery.orderNumber,
                version: QrVersions.auto,
                size: 80,
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
            ),
            
            const SizedBox(width: 20),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${delivery.orderNumber}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Created ${_formatDateTime(delivery.createdAt)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _StatusChip(
                        status: delivery.status,
                        large: true,
                      ),
                      const SizedBox(width: 12),
                      if (delivery.deliveryFee > 0)
                        Chip(
                          label: Text('Fee: \$${delivery.deliveryFee.toStringAsFixed(2)}'),
                          backgroundColor: Colors.green.withOpacity(0.1),
                          side: BorderSide(color: Colors.green.withOpacity(0.3)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Status Management',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Status progression
            _buildStatusProgression(context),
            
            const SizedBox(height: 20),
            
            // Status update buttons
            _buildStatusUpdateButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusProgression(BuildContext context) {
    final statuses = [
      DeliveryStatus.pending,
      DeliveryStatus.assigned,
      DeliveryStatus.pickedUp,
      DeliveryStatus.delivered,
    ];
    
    return Row(
      children: statuses.asMap().entries.map((entry) {
        final index = entry.key;
        final status = entry.value;
        final isActive = _getStatusIndex(delivery.status) >= index;
        final isCurrent = delivery.status == status;
        
        return Expanded(
          child: Row(
            children: [
              // Status dot
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isActive ? _getStatusColor(status) : Colors.grey.shade300,
                  shape: BoxShape.circle,
                  border: isCurrent ? Border.all(color: _getStatusColor(status), width: 3) : null,
                ),
                child: Icon(
                  _getStatusIcon(status),
                  size: 12,
                  color: Colors.white,
                ),
              ),
              
              // Connecting line (except for last item)
              if (index < statuses.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    color: isActive ? _getStatusColor(status) : Colors.grey.shade300,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatusUpdateButtons(BuildContext context) {
    return BlocConsumer<DeliveryBloc, DeliveryState>(
      listener: (context, state) {
        // Show success message when status update completes
        if (!state.isUpdatingStatus && state.error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Status updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        
        // Show error message if status update fails
        if (state.error != null && !state.isUpdatingStatus) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error!),
              backgroundColor: Colors.red,
              action: SnackBarAction(
                label: 'Retry',
                onPressed: () {
                  // Clear error and allow retry
                },
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.isUpdatingStatus;
        
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (delivery.status == DeliveryStatus.pending)
              ElevatedButton.icon(
                onPressed: isLoading ? null : () => _updateStatus(context, DeliveryStatus.assigned),
                icon: isLoading 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.person_add),
                label: Text(isLoading ? 'Updating...' : 'Assign Driver'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              ),
            
            if (delivery.status == DeliveryStatus.assigned)
              ElevatedButton.icon(
                onPressed: isLoading ? null : () => _updateStatus(context, DeliveryStatus.pickedUp),
                icon: isLoading 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.local_shipping),
                label: Text(isLoading ? 'Updating...' : 'Mark Picked Up'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              ),
            
            if (delivery.status == DeliveryStatus.pickedUp)
              ElevatedButton.icon(
                onPressed: isLoading ? null : () => _updateStatus(context, DeliveryStatus.delivered),
                icon: isLoading 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.check_circle),
                label: Text(isLoading ? 'Updating...' : 'Mark Delivered'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            
            if (delivery.status != DeliveryStatus.cancelled && delivery.status != DeliveryStatus.delivered)
              OutlinedButton.icon(
                onPressed: isLoading ? null : () => _showCancelConfirmation(context),
                icon: isLoading 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.cancel),
                label: Text(isLoading ? 'Updating...' : 'Cancel'),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCustomerSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.person,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Customer Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildInfoRow(context, 'Name', delivery.customerName, Icons.person_outline),
            _buildInfoRow(context, 'Phone', delivery.customerPhone, Icons.phone, 
              onTap: () => _callCustomer(context)),
            _buildInfoRow(context, 'Address', delivery.customerAddress, Icons.location_on,
              onTap: () => _openMaps(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliverySection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.delivery_dining,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Delivery Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (delivery.driverName != null)
              _buildInfoRow(context, 'Driver', delivery.driverName!, Icons.local_shipping),
            
            _buildInfoRow(context, 'Total Amount', '\$${delivery.totalAmount.toStringAsFixed(2)}', Icons.attach_money),
            
            if (delivery.deliveryFee > 0)
              _buildInfoRow(context, 'Delivery Fee', '\$${delivery.deliveryFee.toStringAsFixed(2)}', Icons.local_offer),
            
            if (delivery.applicationsCount > 0)
              _buildInfoRow(context, 'Driver Applications', '${delivery.applicationsCount}', Icons.people),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemsSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.restaurant_menu,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Order Items',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ...delivery.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          '${item.quantity}',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (item.notes?.isNotEmpty == true)
                            Text(
                              item.notes!,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      '\$${item.totalPrice.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context) {
    final hasNotes = delivery.notes?.isNotEmpty == true;
    
    if (!hasNotes) {
      return const SizedBox.shrink();
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.note,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Notes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Text(
              delivery.notes!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.timeline,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Timeline',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildTimelineItem(context, 'Order Created', delivery.createdAt, Icons.add_circle, true),
            
            if (delivery.assignedAt != null)
              _buildTimelineItem(context, 'Driver Assigned', delivery.assignedAt!, Icons.person_add, true),
            
            if (delivery.pickedUpAt != null)
              _buildTimelineItem(context, 'Picked Up', delivery.pickedUpAt!, Icons.local_shipping, true),
            
            if (delivery.deliveredAt != null)
              _buildTimelineItem(context, 'Delivered', delivery.deliveredAt!, Icons.check_circle, true),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(BuildContext context, String title, DateTime dateTime, IconData icon, bool completed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: completed ? Colors.green : Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _formatDateTime(dateTime),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to Dashboard'),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, IconData icon, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateStatus(BuildContext context, DeliveryStatus newStatus) {
    // Trigger the status update via BLoC
    context.read<DeliveryBloc>().add(
      DeliveryStatusUpdateRequested(
        deliveryId: delivery.id,
        newStatus: newStatus,
      ),
    );
  }

  void _showCancelConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Delivery'),
        content: Text('Are you sure you want to cancel order #${delivery.orderNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _updateStatus(context, DeliveryStatus.cancelled);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
  }

  void _callCustomer(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Calling ${delivery.customerPhone} - Feature coming soon!')),
    );
  }

  void _openMaps(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening maps to ${delivery.customerAddress} - Feature coming soon!')),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.month}/${dateTime.day}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  Color _getStatusColor(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pending:
        return Colors.orange;
      case DeliveryStatus.assigned:
        return Colors.blue;
      case DeliveryStatus.pickedUp:
        return Colors.purple;
      case DeliveryStatus.delivered:
        return Colors.green;
      case DeliveryStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pending:
        return Icons.pending;
      case DeliveryStatus.assigned:
        return Icons.person;
      case DeliveryStatus.pickedUp:
        return Icons.local_shipping;
      case DeliveryStatus.delivered:
        return Icons.check_circle;
      case DeliveryStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _getStatusText(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pending:
        return 'Pending';
      case DeliveryStatus.assigned:
        return 'Assigned';
      case DeliveryStatus.pickedUp:
        return 'Picked Up';
      case DeliveryStatus.delivered:
        return 'Delivered';
      case DeliveryStatus.cancelled:
        return 'Cancelled';
    }
  }

  int _getStatusIndex(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pending:
        return 0;
      case DeliveryStatus.assigned:
        return 1;
      case DeliveryStatus.pickedUp:
        return 2;
      case DeliveryStatus.delivered:
        return 3;
      case DeliveryStatus.cancelled:
        return 0; // Handle separately
    }
  }
}

class _StatusChip extends StatelessWidget {
  final DeliveryStatus status;
  final bool large;

  const _StatusChip({
    required this.status,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor(status);
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 16 : 12,
        vertical: large ? 8 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(large ? 8 : 6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getStatusIcon(status),
            size: large ? 18 : 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            _getStatusText(status),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: large ? 14 : 12,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pending:
        return Colors.orange;
      case DeliveryStatus.assigned:
        return Colors.blue;
      case DeliveryStatus.pickedUp:
        return Colors.purple;
      case DeliveryStatus.delivered:
        return Colors.green;
      case DeliveryStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pending:
        return Icons.pending;
      case DeliveryStatus.assigned:
        return Icons.person;
      case DeliveryStatus.pickedUp:
        return Icons.local_shipping;
      case DeliveryStatus.delivered:
        return Icons.check_circle;
      case DeliveryStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _getStatusText(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pending:
        return 'Pending';
      case DeliveryStatus.assigned:
        return 'Assigned';
      case DeliveryStatus.pickedUp:
        return 'Picked Up';
      case DeliveryStatus.delivered:
        return 'Delivered';
      case DeliveryStatus.cancelled:
        return 'Cancelled';
    }
  }
}