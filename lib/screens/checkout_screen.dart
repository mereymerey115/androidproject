import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/flora_store.dart';
import '../widgets/common.dart';
import '../widgets/bouquet_preview.dart';
import '../theme/app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() =>
      _CheckoutScreenState();
}

class _CheckoutScreenState
    extends State<CheckoutScreen> {
  static const green = Color(0xFF79966B);

  final form = GlobalKey<FormState>();

  final recipient = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final comment = TextEditingController();

  String deliveryType = 'Courier';

  DateTime? selectedDate;
  String? selectedTime;

  bool initialized = false;
  bool submitting = false;

  static const timeSlots = [
    '09:00 - 12:00',
    '12:00 - 15:00',
    '15:00 - 18:00',
    '18:00 - 21:00',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!initialized) {
      recipient.text =
          context.read<FloraStore>().user?.name ?? '';

      initialized = true;
    }
  }

  @override
  void dispose() {
    recipient.dispose();
    phone.dispose();
    address.dispose();
    comment.dispose();

    super.dispose();
  }

  String get dateText {
    final date = selectedDate;

    if (date == null) {
      return 'Choose date';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> chooseDate() async {
    final today = DateUtils.dateOnly(
      DateTime.now(),
    );

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? today,
      firstDate: today,
      lastDate: today.add(
        const Duration(days: 90),
      ),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  void showError(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
      ),
    );
  }

  bool validSchedule() {
    if (selectedDate == null ||
        selectedTime == null) {
      return false;
    }

    final start = selectedTime!
        .split(' - ')
        .first
        .split(':');

    final date = selectedDate!;

    final deliveryStart = DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(start[0]),
      int.parse(start[1]),
    );

    return !deliveryStart.isBefore(
      DateTime.now(),
    );
  }

  Future<void> placeOrder() async {
    if (submitting) return;

    if (!form.currentState!.validate()) {
      return;
    }

    if (selectedDate == null ||
        selectedTime == null) {
      showError('Choose date and time.');
      return;
    }

    if (!validSchedule()) {
      showError(
        'Choose a future date and time.',
      );
      return;
    }

    final store = context.read<FloraStore>();

    setState(() => submitting = true);

    try {
      await store.checkout(
        deliveryType: deliveryType,
        recipient: recipient.text,
        address: address.text,
        phone: phone.text,
        comment: comment.text,
        deliveryDate: dateText,
        deliveryTime: selectedTime!,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(28),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    height: 180,
                    width: 180,
                    child: Petals(
                      child: FloraArt(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Icon(
                    Icons.check_circle,
                    color: green,
                    size: 48,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Your magical order is ready!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontFamily: 'serif',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    deliveryType == 'Courier'
                        ? 'Our courier is already on the way! '
                        'Delivery takes about '
                        '${FloraStore.courierMinutes} min. '
                        'You can track it in Orders ♡'
                        : 'Your bouquet will be ready for pickup '
                        'in about ${FloraStore.pickupMinutes} min ♡',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text(
                      'Track my order',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (!mounted) return;

      store.navigate(3);

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        showError(
          e.toString().replaceFirst(
            'Exception: ',
            '',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => submitting = false);
      }
    }
  }

  Widget heading(String value) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 8,
        bottom: 15,
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontSize: 23,
          fontFamily: 'serif',
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget deliveryOption(
      String value,
      String title,
      String subtitle,
      IconData icon,
      ) {
    final active = deliveryType == value;
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: submitting
            ? null
            : () {
          setState(() {
            deliveryType = value;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 250,
          ),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: active
                ? colors.primaryContainer
                : colors.surfaceContainerLow,
            borderRadius:
            BorderRadius.circular(22),
            border: Border.all(
              color: active
                  ? green
                  : colors.outlineVariant,
              width: active ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: colors.primary,
                size: 33,
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Icon(
                active
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                color: green,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: !submitting,
        keyboardType: keyboard,
        maxLines: lines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(
            icon,
            color: green,
          ),
        ),
      ),
    );
  }

  Widget deliveryForm() {
    return Form(
      key: form,
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.stretch,
        children: [
          heading('Delivery method'),

          Row(
            children: [
              deliveryOption(
                'Courier',
                'Courier delivery',
                '1 500 ₸\n~${FloraStore.courierMinutes} min',
                Icons.local_shipping_outlined,
              ),
              const SizedBox(width: 12),
              deliveryOption(
                'Pickup',
                'Self pickup',
                'Free\nready in ~${FloraStore.pickupMinutes} min',
                Icons.storefront_outlined,
              ),
            ],
          ),

          const SizedBox(height: 24),

          heading('Recipient details'),

          field(
            controller: recipient,
            label: 'Recipient name',
            icon: Icons.person_outline,
            validator: (value) {
              return value == null ||
                  value.trim().isEmpty
                  ? 'Enter recipient name'
                  : null;
            },
          ),

          field(
            controller: phone,
            label: 'Phone number',
            hint: '+7 700 000 00 00',
            keyboard: TextInputType.phone,
            icon: Icons.phone_outlined,
            validator: (value) {
              final digits = (value ?? '')
                  .replaceAll(RegExp(r'\D'), '');

              if (digits.length < 10 ||
                  digits.length > 15) {
                return 'Enter a valid phone number';
              }

              return null;
            },
          ),

          if (deliveryType == 'Courier')
            field(
              controller: address,
              label: 'Delivery address',
              hint: 'City, street, house, apartment',
              icon: Icons.location_on_outlined,
              lines: 2,
              validator: (value) {
                return value == null ||
                    value.trim().isEmpty
                    ? 'Enter delivery address'
                    : null;
              },
            ),

          const SizedBox(height: 12),

          heading(
            deliveryType == 'Courier'
                ? 'Delivery schedule'
                : 'Pickup schedule',
          ),

          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(
                Icons.calendar_month,
                color: green,
              ),
              title: Text(dateText),
              trailing: const Icon(
                Icons.chevron_right,
              ),
              onTap: submitting ? null : chooseDate,
            ),
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            initialValue: selectedTime,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Choose time',
              prefixIcon: Icon(
                Icons.access_time,
                color: green,
              ),
            ),
            items: timeSlots.map((time) {
              return DropdownMenuItem(
                value: time,
                child: Text(time),
              );
            }).toList(),
            onChanged: submitting
                ? null
                : (value) {
              setState(() {
                selectedTime = value;
              });
            },
          ),

          const SizedBox(height: 18),

          field(
            controller: comment,
            label: deliveryType == 'Courier'
                ? 'Note for courier'
                : 'Order note',
            hint: 'Entrance, floor, additional wishes...',
            icon: Icons.message_outlined,
            lines: 3,
          ),
        ],
      ),
    );
  }

  Widget priceRow(
      String label,
      double value,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 7,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label),
          ),
          Text(
            money(value),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget summary(FloraStore store) {
    final colors = Theme.of(context).colorScheme;

    final fee = deliveryType == 'Courier'
        ? FloraStore.courierFee
        : 0.0;

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.stretch,
          children: [
            heading('Your magical bouquet'),

            BouquetPreview(
              flowers: store.flowers,
              selection: store.selection,
              paper: store.paper,
              ribbon: store.ribbon,
              card: store.card,
            ),

            const SizedBox(height: 15),

            ...store.flowers.where((flower) {
              return store.selection.containsKey(
                flower.id,
              );
            }).map((flower) {
              final quantity =
              store.selection[flower.id]!;

              return Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 5,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${flower.name} × $quantity',
                      ),
                    ),
                    Text(
                      money(
                        flower.price * quantity,
                      ),
                    ),
                  ],
                ),
              );
            }),

            const Divider(height: 26),

            priceRow('Bouquet', store.total),
            priceRow('Delivery', fee),

            const Divider(height: 26),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  money(store.total + fee),
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: submitting ||
                  store.busy ||
                  store.count == 0
                  ? null
                  : placeOrder,
              icon: submitting
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
                  : const Icon(
                Icons.shopping_bag_outlined,
              ),
              label: Text(
                submitting
                    ? 'Placing order...'
                    : 'Place Order ♡',
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Demo checkout · No real payment',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget banner() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: fairyGradient,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'Send a little magic',
                  style: TextStyle(
                    fontSize: 29,
                    color: Color(0xFF567649),
                    fontFamily: 'serif',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'A beautiful surprise for '
                      'someone special. ♡',
                  style: TextStyle(
                    color: Color(0xFF755B69),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const SizedBox(
            width: 110,
            height: 150,
            child: FloraArt(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();

    return PopScope(
      canPop: !submitting,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Flora Checkout ❀'),
          centerTitle: true,
          automaticallyImplyLeading: !submitting,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 1050,
                ),
                child: Column(
                  children: [
                    banner(),

                    const SizedBox(height: 25),

                    LayoutBuilder(
                      builder: (_, constraints) {
                        if (constraints.maxWidth >= 750) {
                          return Row(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 6,
                                child: deliveryForm(),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 5,
                                child: summary(store),
                              ),
                            ],
                          );
                        }

                        return Column(
                          children: [
                            deliveryForm(),
                            const SizedBox(height: 20),
                            summary(store),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}