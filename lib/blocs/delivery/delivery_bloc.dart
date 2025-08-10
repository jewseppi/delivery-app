import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import '../../models/delivery_request.dart';

// Delivery Events
abstract class DeliveryEvent extends Equatable {
  const DeliveryEvent();
  @override
  List<Object?> get props => [];
}

class DeliveryLoadRequested extends DeliveryEvent {}

class DeliveryCreateRequested extends DeliveryEvent {
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String? orderNotes;
  final String? deliveryNotes;

  const DeliveryCreateRequested({
    required this.orderNumber,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    this.orderNotes,
    this.deliveryNotes,
  });

  @override
  List<Object?> get props => [
        orderNumber,
        customerName,
        customerPhone,
        deliveryAddress,
        orderNotes,
        deliveryNotes,
      ];
}

class DeliveryRefreshRequested extends DeliveryEvent {}

class DeliveryStatusUpdateRequested extends DeliveryEvent {
  final String deliveryId;
  final DeliveryStatus newStatus;

  const DeliveryStatusUpdateRequested({
    required this.deliveryId,
    required this.newStatus,
  });

  @override
  List<Object?> get props => [deliveryId, newStatus];
}

// Delivery States
class DeliveryState extends Equatable {
  final List<DeliveryRequest> deliveries;
  final bool isLoading;
  final String? error;
  final bool isCreating;
  final bool isUpdatingStatus;

  const DeliveryState({
    this.deliveries = const [],
    this.isLoading = false,
    this.error,
    this.isCreating = false,
    this.isUpdatingStatus = false,
  });

  DeliveryState copyWith({
    List<DeliveryRequest>? deliveries,
    bool? isLoading,
    String? error,
    bool? isCreating,
    bool? isUpdatingStatus,
  }) {
    return DeliveryState(
      deliveries: deliveries ?? this.deliveries,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isCreating: isCreating ?? this.isCreating,
      isUpdatingStatus: isUpdatingStatus ?? this.isUpdatingStatus,
    );
  }

  @override
  List<Object?> get props => [deliveries, isLoading, error, isCreating, isUpdatingStatus];
}

// Delivery BLoC
class DeliveryBloc extends Bloc<DeliveryEvent, DeliveryState> {
  final Dio _dio;

  DeliveryBloc({required Dio dio})
      : _dio = dio,
        super(const DeliveryState()) {
    
    on<DeliveryLoadRequested>(_onLoadRequested);
    on<DeliveryCreateRequested>(_onCreateRequested);
    on<DeliveryRefreshRequested>(_onRefreshRequested);
    on<DeliveryStatusUpdateRequested>(_onStatusUpdateRequested);
  }

  Future<void> _onLoadRequested(
    DeliveryLoadRequested event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    try {
      final response = await _dio.get('http://localhost:3000/api/v1/delivery_requests');
      final List<dynamic> data = response.data;
      final deliveries = data.map((json) => DeliveryRequest.fromJson(json)).toList();
      
      emit(state.copyWith(
        deliveries: deliveries,
        isLoading: false,
      ));
    } catch (e) {
      print('Error loading deliveries: $e');
      emit(state.copyWith(
        error: e.toString(),
        isLoading: false,
      ));
    }
  }

  Future<void> _onCreateRequested(
    DeliveryCreateRequested event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(isCreating: true));

    try {
      final response = await _dio.post(
        'http://localhost:3000/api/v1/delivery_requests',
        data: {
          'delivery_request': {
            'order_number': event.orderNumber,
            'customer_name': event.customerName,
            'customer_phone': event.customerPhone,
            'delivery_address': event.deliveryAddress,
            'pickup_address': 'Restaurant Address', // This should come from restaurant profile
            'pickup_latitude': 37.7749, // Restaurant coordinates
            'pickup_longitude': -122.4194,
            'delivery_latitude': 37.7849, // In real app, geocode the address
            'delivery_longitude': -122.4094,
            'order_notes': event.orderNotes,
            'delivery_notes': event.deliveryNotes,
          }
        },
      );

      final newDelivery = DeliveryRequest.fromJson(response.data);
      final updatedDeliveries = [newDelivery, ...state.deliveries];
      
      emit(state.copyWith(
        deliveries: updatedDeliveries,
        isCreating: false,
      ));
    } catch (e) {
      print('Error creating delivery: $e');
      emit(state.copyWith(
        error: e.toString(),
        isCreating: false,
      ));
    }
  }

  Future<void> _onRefreshRequested(
    DeliveryRefreshRequested event,
    Emitter<DeliveryState> emit,
  ) async {
    add(DeliveryLoadRequested());
  }

  Future<void> _onStatusUpdateRequested(
    DeliveryStatusUpdateRequested event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(isUpdatingStatus: true));

    try {
      // Call your API to update the delivery status
      final response = await _dio.put(
        'http://localhost:3000/api/v1/delivery_requests/${event.deliveryId}',
        data: {
          'delivery_request': {
            'status': event.newStatus.name,
          }
        },
      );

      if (response.statusCode == 200) {
        // Update was successful, now update the local state
        final updatedDeliveries = state.deliveries.map((delivery) {
          if (delivery.id == event.deliveryId) {
            // Update the delivery with new status and timestamp
            DateTime? assignedAt = delivery.assignedAt;
            DateTime? pickedUpAt = delivery.pickedUpAt;
            DateTime? deliveredAt = delivery.deliveredAt;
            
            final now = DateTime.now();
            
            // Set appropriate timestamp based on new status
            switch (event.newStatus) {
              case DeliveryStatus.assigned:
                assignedAt = now;
                break;
              case DeliveryStatus.pickedUp:
                pickedUpAt = now;
                break;
              case DeliveryStatus.delivered:
                deliveredAt = now;
                break;
              case DeliveryStatus.pending:
              case DeliveryStatus.cancelled:
                // Don't set timestamps for these
                break;
            }
            
            return delivery.copyWith(
              status: event.newStatus,
              assignedAt: assignedAt,
              pickedUpAt: pickedUpAt,
              deliveredAt: deliveredAt,
            );
          }
          return delivery;
        }).toList();

        emit(state.copyWith(
          deliveries: updatedDeliveries,
          isUpdatingStatus: false,
        ));
      } else {
        throw Exception('Failed to update delivery status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error updating delivery status: $e');
      emit(state.copyWith(
        error: 'Failed to update delivery status: ${e.toString()}',
        isUpdatingStatus: false,
      ));
    }
  }
}