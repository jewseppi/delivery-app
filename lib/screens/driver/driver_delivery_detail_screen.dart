import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/delivery_request.dart';
import '../../blocs/delivery/delivery_bloc.dart';
import '../../theme_provider.dart';

class DriverDeliveryDetailScreen extends StatelessWidget {
  final DeliveryRequest delivery;

  const DriverDeliveryDetailScreen({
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
            
            // Delivery Status Section
            _buildDeliveryStatusSection(context),
            
            const SizedBox(height: 24),
            
            // Route Information
            _buildRouteSection(context),
            
            const SizedBox(height: 24),
            
            // Customer Information
            _buildCustomerSection(context),
            
            const SizedBox(height: 24),
            
            // Order Information
            _buildOrderSection(context),
            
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
            
            // Driver Action Buttons
            _buildDriverActionButtons(context),
            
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
                          label: Text('Earn: \$${delivery.deliveryFee.toStringAsFixed(2)}'),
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

  Widget _buildDeliveryStatusSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_shipping,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Delivery Progress',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Status progression for drivers (simpler than restaurant view)
            _buildDriverStatusProgression(context),
            
            const SizedBox(height: 20),
            
            // Status update buttons for drivers
            _buildDriverStatusButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverStatusProgression(BuildContext context) {
    final driverStatuses = [
      DeliveryStatus.assigned,
      DeliveryStatus.pickedUp,
      DeliveryStatus.delivered,
    ];
    
    return Row(
      children: driverStatuses.asMap().entries.map((entry) {
        final index = entry.key;
        final status = entry.value;
        final isActive = _getDriverStatusIndex(delivery.status) >= index;
        final isCurrent = delivery.status == status;
        
        return Expanded(
          child: Row(
            children: [
              // Status dot
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isActive ? _getStatusColor(status) : Colors.grey.shade300,
                  shape: BoxShape.circle,
                  border: isCurrent ? Border.all(color: _getStatusColor(status), width: 3) : null,
                ),
                child: Icon(
                  _getStatusIcon(status),
                  size: 14,
                  color: Colors.white,
                ),
              ),
              
              // Connecting line (except for last item)
              if (index < driverStatuses.length - 1)
                Expanded(
                  child: Container(
                    height: 3,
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

  Widget _buildDriverStatusButtons(BuildContext context) {
    return BlocConsumer<DeliveryBloc, DeliveryState>(
      listener: (context, state) {
        if (!state.isUpdatingStatus && state.error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Status updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        
        if (state.error != null && !state.isUpdatingStatus) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error!),
              backgroundColor: Colors.red,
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
            // Show appropriate button based on current status
            if (delivery.status == DeliveryStatus.pending)
              ElevatedButton.icon(
                onPressed: isLoading ? null : () => _updateStatus(context, DeliveryStatus.assigned),
                icon: isLoading 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.check),
                label: Text(isLoading ? 'Accepting...' : 'Accept Delivery'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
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
          ],
        );
      },
    );
  }

  Widget _buildRouteSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.route,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Route Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Pickup location
            _buildRouteItem(
              context,
              'Pickup',
              delivery.restaurantName,
              'Restaurant Location', // In real app, this would be the actual address
              Icons.store,
              Colors.blue,
              onTap: () => _openPickupMaps(context),
            ),
            
            const SizedBox(height: 12),
            
            // Route line
            Row(
              children: [
                const SizedBox(width: 20),
                Container(
                  width: 2,
                  height: 30,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Estimated distance: 2.5 miles • 8 min drive',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Delivery location
            _buildRouteItem(
              context,
              'Delivery',
              delivery.customerName,
              delivery.customerAddress,
              Icons.location_on,
              Colors.red,
              onTap: () => _openDeliveryMaps(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteItem(BuildContext context, String type, String name, String address, IconData icon, Color color, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$type - $name',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    address,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.navigation,
                color: color,
              ),
          ],
        ),
      ),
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
              onTap: () => _openDeliveryMaps(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.receipt,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Order Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildInfoRow(context, 'Restaurant', delivery.restaurantName, Icons.store),
            _buildInfoRow(context, 'Order Total', '\$${delivery.totalAmount.toStringAsFixed(2)}', Icons.attach_money),
            _buildInfoRow(context, 'Your Earnings', '\$${delivery.deliveryFee.toStringAsFixed(2)}', Icons.monetization_on),
            
            if (delivery.applicationsCount > 0)
              _buildInfoRow(context, 'Applications', '${delivery.applicationsCount}', Icons.people),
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
                  'Special Instructions',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
              ),
              child: Text(
                delivery.notes!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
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
              _buildTimelineItem(context, 'Accepted by You', delivery.assignedAt!, Icons.check_circle, true),
            
            if (delivery.pickedUpAt != null)
              _buildTimelineItem(context, 'Picked Up', delivery.pickedUpAt!, Icons.local_shipping, true),
            
            if (delivery.deliveredAt != null)
              _buildTimelineItem(context, 'Delivered', delivery.deliveredAt!, Icons.done_all, true),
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

  Widget _buildDriverActionButtons(BuildContext context) {
    return Column(
      children: [
        // Primary action based on status
        SizedBox(
          width: double.infinity,
          child: _getPrimaryActionButton(context),
        ),
        
        const SizedBox(height: 12),
        
        // Secondary actions
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _callCustomer(context),
                icon: const Icon(Icons.phone),
                label: const Text('Call Customer'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openDeliveryMaps(context),
                icon: const Icon(Icons.navigation),
                label: const Text('Navigate'),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        // Back button
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to Dashboard'),
          ),
        ),
      ],
    );
  }

  Widget _getPrimaryActionButton(BuildContext context) {
    switch (delivery.status) {
      case DeliveryStatus.pending:
        return ElevatedButton.icon(
          onPressed: () => _updateStatus(context, DeliveryStatus.assigned),
          icon: const Icon(Icons.check),
          label: const Text('Accept This Delivery'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        );
        
      case DeliveryStatus.assigned:
        return ElevatedButton.icon(
          onPressed: () => _updateStatus(context, DeliveryStatus.pickedUp),
          icon: const Icon(Icons.local_shipping),
          label: const Text('Mark as Picked Up'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        );
        
      case DeliveryStatus.pickedUp:
        return ElevatedButton.icon(
          onPressed: () => _updateStatus(context, DeliveryStatus.delivered),
          icon: const Icon(Icons.check_circle),
          label: const Text('Mark as Delivered'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        );
        
      case DeliveryStatus.delivered:
        return ElevatedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.done_all),
          label: const Text('Delivery Completed'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        );
        
      case DeliveryStatus.cancelled:
        return ElevatedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.cancel),
          label: const Text('Delivery Cancelled'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        );
    }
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
    context.read<DeliveryBloc>().add(
      DeliveryStatusUpdateRequested(
        deliveryId: delivery.id,
        newStatus: newStatus,
      ),
    );
  }

  void _callCustomer(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Calling ${delivery.customerPhone} - Feature coming soon!')),
    );
  }

  void _openPickupMaps(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening maps to ${delivery.restaurantName} - Feature coming soon!')),
    );
  }

  void _openDeliveryMaps(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening maps to ${delivery.customerAddress} - Feature coming soon!')),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.month}/${dateTime.day}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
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
        return Icons.check;
      case DeliveryStatus.pickedUp:
        return Icons.local_shipping;
      case DeliveryStatus.delivered:
        return Icons.check_circle;
      case DeliveryStatus.cancelled:
        return Icons.cancel;
    }
  }

  int _getDriverStatusIndex(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pending:
        return -1; // Not started
      case DeliveryStatus.assigned:
        return 0;
      case DeliveryStatus.pickedUp:
        return 1;
      case DeliveryStatus.delivered:
        return 2;
      case DeliveryStatus.cancelled:
        return -1; // Handle separately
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
        return Icons.check;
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
        return 'Available';
      case DeliveryStatus.assigned:
        return 'Accepted';
      case DeliveryStatus.pickedUp:
        return 'Picked Up';
      case DeliveryStatus.delivered:
        return 'Delivered';
      case DeliveryStatus.cancelled:
        return 'Cancelled';
    }
  }
}