import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../../models/delivery_details.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _postalController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final user = ref.read(profileViewModelProvider).user;
    _fullNameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _addressController = TextEditingController(text: user?.address ?? '');
    _cityController = TextEditingController();
    _postalController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _postalController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final cart = ref.read(cartViewModelProvider);
    final checkout = ref.read(checkoutViewModelProvider);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final orderId = await checkout.placeOrder(
      items: cart.items,
      deliveryDetails: DeliveryDetails(
        fullName: _fullNameController.text,
        phone: _phoneController.text,
        addressLine1: _addressController.text,
        city: _cityController.text,
        postalCode: _postalController.text,
        notes: _notesController.text,
      ),
    );

    if (!mounted || orderId == null) {
      return;
    }

    await ref.read(cartViewModelProvider).loadCart();
    await ref.read(ordersViewModelProvider).loadOrders();

    if (!mounted) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Order placed'),
        content: Text('Your order #${orderId.substring(0, 6)} is confirmed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartViewModelProvider);
    final checkout = ref.watch(checkoutViewModelProvider);

    if (cart.items.isEmpty) {
      return const Scaffold(
        body: EmptyState(
          title: 'No items to checkout',
          message: 'Add products to your cart before placing an order.',
          icon: Icons.shopping_cart_outlined,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.horizontalPadding,
            12,
            AppConstants.horizontalPadding,
            32,
          ),
          children: [
            Text(
              'Delivery details',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Full name',
              controller: _fullNameController,
              prefixIcon: Icons.person_outline,
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Phone',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              prefixIcon: Icons.call_outlined,
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Address',
              controller: _addressController,
              maxLines: 2,
              prefixIcon: Icons.location_on_outlined,
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'City',
                    controller: _cityController,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Required'
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    label: 'Postal code',
                    controller: _postalController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Delivery notes',
              controller: _notesController,
              maxLines: 3,
              prefixIcon: Icons.note_alt_outlined,
              hintText: 'Optional instructions',
            ),
            const SizedBox(height: 28),
            Text(
              'Order summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    ...cart.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text('${item.name} x${item.quantity}'),
                            ),
                            Text(formatCurrency(item.totalPrice)),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 26),
                    Row(
                      children: [
                        const Expanded(child: Text('Subtotal')),
                        Text(formatCurrency(cart.subtotal)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Expanded(child: Text('Delivery')),
                        Text(formatCurrency(AppConstants.deliveryFee)),
                      ],
                    ),
                    const Divider(height: 26),
                    Row(
                      children: [
                        Text(
                          'Total',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          formatCurrency(cart.total),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (checkout.errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                checkout.errorMessage!,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.red),
              ),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Place order',
              icon: Icons.verified_outlined,
              isLoading: checkout.isLoading,
              onPressed: _placeOrder,
            ),
          ],
        ),
      ),
    );
  }
}
