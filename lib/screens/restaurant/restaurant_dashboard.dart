import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import '../../blocs/delivery/delivery_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../models/delivery_request.dart';
import '../../theme_provider.dart';
import 'create_delivery_screen.dart';
import 'delivery_detail_screen.dart';

class RestaurantDashboard extends StatefulWidget {
  const RestaurantDashboard({super.key});

  @override
  State<RestaurantDashboard> createState() => _RestaurantDashboardState();
}

class _RestaurantDashboardState extends State<RestaurantDashboard> {
  @override
  void initState() {
    super.initState();
    // Load deliveries when dashboard opens
    context.read<DeliveryBloc>().add(DeliveryLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Dashboard'),
        actions: [
          // Refresh functionality
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Refresh deliveries using the correct event name
              context.read<DeliveryBloc>().add(DeliveryRefreshRequested());
            },
            tooltip: 'Refresh',
          ),
          // Logout functionality (door icon)
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Show confirmation dialog before logout
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // Logout user using the correct event name
                        context.read<AuthBloc>().add(AuthLogoutRequested());
                      },
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
            },
            tooltip: 'Logout',
          ),
          // Theme toggle inline with other icons
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return IconButton(
                onPressed: themeProvider.toggleTheme,
                icon: Icon(
                  themeProvider.isDarkMode 
                      ? Icons.light_mode_rounded 
                      : Icons.dark_mode_rounded,
                  color: themeProvider.isDarkMode 
                      ? Colors.amber.shade300 
                      : Colors.indigo.shade600,
                ),
                tooltip: themeProvider.isDarkMode 
                    ? 'Switch to Light Mode' 
                    : 'Switch to Dark Mode',
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32, // Account for padding
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats cards section
                    _buildStatsSection(),
                    
                    const SizedBox(height: 24),
                    
                    // Recent deliveries section  
                    _buildRecentDeliveriesSection(),
                    
                    // Add flexible space to push content up
                    const SizedBox(height: 100), // Bottom padding
                  ],
                ),
              ),
            );
          },
        ),
      ),
      // Add floating action button for "New Delivery"
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Navigate to existing create delivery form
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateDeliveryScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Delivery'),
      ),
    );
  }

  Widget _buildStatsSection() {
    return BlocBuilder<DeliveryBloc, DeliveryState>(
      builder: (context, state) {
        // Calculate real stats from delivery data
        final totalDeliveries = state.deliveries.length;
        final todaysDeliveries = _getTodaysDeliveries(state.deliveries);
        final pendingDeliveries = state.deliveries.where((d) => d.status == DeliveryStatus.pending).length;
        final inProgressDeliveries = state.deliveries.where((d) => 
          d.status == DeliveryStatus.assigned || d.status == DeliveryStatus.pickedUp).length;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Today\'s Overview',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (state.isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Use LayoutBuilder to handle responsive design
            LayoutBuilder(
              builder: (context, constraints) {
                // If screen is wide enough, show cards in a row
                if (constraints.maxWidth > 600) {
                  return Row(
                    children: [
                      Expanded(child: _buildStatCard('Today\'s\nOrders', todaysDeliveries.toString(), Icons.calendar_today, Colors.blue)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildStatCard('Pending', pendingDeliveries.toString(), Icons.pending_actions, Colors.orange)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildStatCard('In Progress', inProgressDeliveries.toString(), Icons.local_shipping, Colors.green)),
                    ],
                  );
                } else {
                  // On smaller screens, stack them vertically
                  return Column(
                    children: [
                      _buildStatCard('Today\'s Orders', todaysDeliveries.toString(), Icons.calendar_today, Colors.blue),
                      const SizedBox(height: 12),
                      _buildStatCard('Pending', pendingDeliveries.toString(), Icons.pending_actions, Colors.orange),
                      const SizedBox(height: 12),
                      _buildStatCard('In Progress', inProgressDeliveries.toString(), Icons.local_shipping, Colors.green),
                    ],
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  int _getTodaysDeliveries(List<DeliveryRequest> deliveries) {
    final today = DateTime.now();
    return deliveries.where((delivery) {
      return delivery.createdAt.year == today.year &&
             delivery.createdAt.month == today.month &&
             delivery.createdAt.day == today.day;
    }).length;
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentDeliveriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Deliveries',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            BlocBuilder<DeliveryBloc, DeliveryState>(
              builder: (context, state) {
                return TextButton.icon(
                  onPressed: state.deliveries.length > 5 ? () {
                    // Navigate to full delivery list (we'll build this later)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Full delivery list coming soon!')),
                    );
                  } : null,
                  icon: const Icon(Icons.list, size: 16),
                  label: Text('View All (${state.deliveries.length})'),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Show actual deliveries or empty/loading/error states
        BlocBuilder<DeliveryBloc, DeliveryState>(
          builder: (context, state) {
            // Loading state
            if (state.isLoading && state.deliveries.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        'Loading deliveries...',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              );
            }
            
            // Error state
            if (state.error != null) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Theme.of(context).colorScheme.error,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load deliveries',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.error!,
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<DeliveryBloc>().add(DeliveryRefreshRequested());
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }
            
            // Empty state
            if (state.deliveries.isEmpty) {
              return _buildEmptyState();
            }
            
            // Show actual deliveries (most recent first)
            final recentDeliveries = state.deliveries.take(5).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
            
            return Column(
              children: [
                // Add refresh indicator at top if loading
                if (state.isLoading)
                  Container(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Refreshing...',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                
                // Delivery list
                ...recentDeliveries.map((delivery) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _getStatusColor(delivery.status),
                        child: Icon(
                          _getStatusIcon(delivery.status),
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      title: Row(
                        children: [
                          Text('Order #${delivery.orderNumber}'),
                          const SizedBox(width: 8),
                          // QR code indicator
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey, width: 1),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: const Icon(Icons.qr_code, size: 12),
                          ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(delivery.customerName),
                          Text(
                            _formatTimestamp(delivery.createdAt),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Chip(
                            label: Text(
                              _getStatusText(delivery.status),
                              style: const TextStyle(fontSize: 12),
                            ),
                            backgroundColor: _getStatusColor(delivery.status).withOpacity(0.1),
                          ),
                          if (delivery.deliveryFee > 0)
                            Text(
                              'Fee: \$' + delivery.deliveryFee.toStringAsFixed(2),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                        ],
                      ),
                      onTap: () {
                        // Navigate to delivery details
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DeliveryDetailScreen(delivery: delivery),
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
                
                // Show more indicator if there are more deliveries
                if (state.deliveries.length > 5)
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      '${state.deliveries.length - 5} more deliveries...',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.delivery_dining,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No deliveries yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first delivery request to get started',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to existing create delivery form
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateDeliveryScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Delivery'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${dateTime.month}/${dateTime.day} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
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