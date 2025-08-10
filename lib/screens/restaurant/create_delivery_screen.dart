import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:math';
import 'dart:async';
import '../../blocs/delivery/delivery_bloc.dart';

class CreateDeliveryScreen extends StatefulWidget {
  const CreateDeliveryScreen({super.key});

  @override
  State<CreateDeliveryScreen> createState() => _CreateDeliveryScreenState();
}

class _CreateDeliveryScreenState extends State<CreateDeliveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _deliveryAddressController = TextEditingController();
  final _orderNotesController = TextEditingController();
  final _deliveryNotesController = TextEditingController();

  String _generatedOrderNumber = '';
  List<String> _addressSuggestions = [];
  bool _showAddressSuggestions = false;
  
  @override
  void initState() {
    super.initState();
    _generateOrderNumber();
  }

  void _generateOrderNumber() {
    // Generate 5-character alphanumeric code
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    final orderNumber = List.generate(5, (index) => chars[random.nextInt(chars.length)]).join();
    
    setState(() {
      _generatedOrderNumber = orderNumber;
    });
  }

  void _searchAddress(String query) {
    if (query.length < 3) {
      setState(() {
        _addressSuggestions = [];
        _showAddressSuggestions = false;
      });
      return;
    }

    // Mock address suggestions
    setState(() {
      _addressSuggestions = [
        '$query Main Street, Toronto, ON M5V 3A8',
        '$query King Street West, Toronto, ON M5H 1A1',
        '$query Queen Street East, Toronto, ON M5A 1S2',
        '$query Bloor Street West, Toronto, ON M6H 1M1',
        '$query Dundas Street West, Toronto, ON M6J 1Z4',
      ];
      _showAddressSuggestions = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Delivery'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _generateOrderNumber,
            tooltip: 'Generate New Order Number',
          ),
        ],
      ),
      body: BlocListener<DeliveryBloc, DeliveryState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error!)),
            );
          }
          if (!state.isCreating && _generatedOrderNumber.isNotEmpty) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Delivery request created!')),
            );
          }
        },
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Much smaller Order Number Display with Real QR Code
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.qr_code,
                              size: 32.w,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Order Number',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  Text(
                                    _generatedOrderNumber,
                                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 3,
                                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: _generateOrderNumber,
                              icon: Icon(
                                Icons.refresh,
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                              tooltip: 'Generate New',
                            ),
                          ],
                        ),
                      ),
                      
                      SizedBox(height: 16.h),
                      
                      // ALL FIELDS IN VERTICAL SINGLE COLUMN
                      // Customer Name
                      TextFormField(
                        controller: _customerNameController,
                        decoration: const InputDecoration(
                          labelText: 'Customer Name *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Required';
                          }
                          return null;
                        },
                      ),
                      
                      SizedBox(height: 16.h),
                      
                      // Customer Phone
                      TextFormField(
                        controller: _customerPhoneController,
                        decoration: InputDecoration(
                          labelText: 'Phone *',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.phone),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.dialpad),
                            onPressed: () => _showPhoneKeypad(),
                          ),
                        ),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9\-\(\)\+\s]')),
                        ],
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Required';
                          }
                          return null;
                        },
                      ),
                      
                      SizedBox(height: 16.h),
                      
                      // Address with Autocomplete
                      Column(
                        children: [
                          TextFormField(
                            controller: _deliveryAddressController,
                            decoration: InputDecoration(
                              labelText: 'Delivery Address *',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.location_on),
                              suffixIcon: _deliveryAddressController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _deliveryAddressController.clear();
                                        setState(() {
                                          _showAddressSuggestions = false;
                                        });
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: _searchAddress,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Required';
                              }
                              return null;
                            },
                          ),
                          
                          // Address Suggestions
                          if (_showAddressSuggestions && _addressSuggestions.isNotEmpty)
                            Container(
                              margin: EdgeInsets.only(top: 4.h),
                              height: 120.h,
                              decoration: BoxDecoration(
                                border: Border.all(color: Theme.of(context).colorScheme.outline.withOpacity(0.5)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListView.builder(
                                itemCount: _addressSuggestions.length,
                                itemBuilder: (context, index) {
                                  final address = _addressSuggestions[index];
                                  return ListTile(
                                    dense: true,
                                    leading: const Icon(Icons.location_on, size: 16),
                                    title: Text(
                                      address,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    onTap: () {
                                      _deliveryAddressController.text = address;
                                      setState(() {
                                        _showAddressSuggestions = false;
                                      });
                                    },
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                      
                      SizedBox(height: 16.h),
                      
                      // Order Notes
                      TextFormField(
                        controller: _orderNotesController,
                        decoration: const InputDecoration(
                          labelText: 'Order Notes',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.note),
                          hintText: 'Special requirements...',
                        ),
                        maxLines: 2,
                      ),
                      
                      SizedBox(height: 16.h),
                      
                      // Delivery Notes
                      TextFormField(
                        controller: _deliveryNotesController,
                        decoration: const InputDecoration(
                          labelText: 'Delivery Notes',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.delivery_dining),
                          hintText: 'Apt #, gate code...',
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Create Button
            Container(
              padding: EdgeInsets.all(16.w),
              child: BlocBuilder<DeliveryBloc, DeliveryState>(
                builder: (context, state) {
                  return SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: state.isCreating ? null : _createDelivery,
                      child: state.isCreating
                          ? const CircularProgressIndicator()
                          : const Text('Create Delivery Request', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPhoneKeypad() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        child: Container(
          width: 320,
          padding: const EdgeInsets.all(20),
          child: PhoneKeypadModal(
            onNumberTap: (number) {
              final currentText = _customerPhoneController.text;
              _customerPhoneController.text = currentText + number;
            },
            onBackspace: () {
              final currentText = _customerPhoneController.text;
              if (currentText.isNotEmpty) {
                _customerPhoneController.text = currentText.substring(0, currentText.length - 1);
              }
            },
            onClear: () {
              _customerPhoneController.clear();
            },
            onDone: () {
              Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }

  void _createDelivery() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<DeliveryBloc>().add(
        DeliveryCreateRequested(
          orderNumber: _generatedOrderNumber,
          customerName: _customerNameController.text.trim(),
          customerPhone: _customerPhoneController.text.trim(),
          deliveryAddress: _deliveryAddressController.text.trim(),
          orderNotes: _orderNotesController.text.trim().isEmpty
              ? null
              : _orderNotesController.text.trim(),
          deliveryNotes: _deliveryNotesController.text.trim().isEmpty
              ? null
              : _deliveryNotesController.text.trim(),
        ),
      );
    }
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _deliveryAddressController.dispose();
    _orderNotesController.dispose();
    _deliveryNotesController.dispose();
    super.dispose();
  }
}

// Custom Phone Keypad Modal
class PhoneKeypadModal extends StatelessWidget {
  final Function(String) onNumberTap;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onDone;

  const PhoneKeypadModal({
    super.key,
    required this.onNumberTap,
    required this.onBackspace,
    required this.onClear,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Phone Keypad',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            IconButton(
              onPressed: onDone,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Keypad Grid - Wider and no scrolling
        SizedBox(
          height: 260,
          width: 280,
          child: Column(
            children: [
              // Rows 1-3
              for (int row = 0; row < 3; row++)
                Expanded(
                  child: Row(
                    children: [
                      for (int col = 0; col < 3; col++)
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.all(4),
                            child: _KeypadButton(
                              text: (row * 3 + col + 1).toString(),
                              onTap: () => onNumberTap((row * 3 + col + 1).toString()),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              // Bottom row: *, 0, #
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        child: _KeypadButton(
                          text: '*',
                          onTap: () => onNumberTap('*'),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        child: _KeypadButton(
                          text: '0',
                          onTap: () => onNumberTap('0'),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        child: _KeypadButton(
                          text: '#',
                          onTap: () => onNumberTap('#'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Special buttons row
        SizedBox(
          width: 280,
          height: 50,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(4),
                  child: _KeypadButton(
                    text: '+',
                    onTap: () => onNumberTap('+'),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(4),
                  child: _KeypadButton(
                    text: '-',
                    onTap: () => onNumberTap('-'),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(4),
                  child: _KeypadButton(
                    icon: Icons.backspace,
                    onTap: onBackspace,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Action buttons
        SizedBox(
          width: 280,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onClear,
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onDone,
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final String? text;
  final IconData? icon;
  final VoidCallback onTap;

  const _KeypadButton({
    this.text,
    this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: icon != null
                ? Icon(icon, size: 24)
                : Text(
                    text!,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}