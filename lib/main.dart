import 'package:flutter/material.dart';

void main() => runApp(const CampusCafeApp());

class CampusCafeApp extends StatelessWidget {
  const CampusCafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EventTicketing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF002060),
        useMaterial3: true,
      ),
      home: const OrderPage(),
    );
  }
}
class EventList {
  final String name;
  final double price; // in GHS
  const EventList(this.name, this.price);
}

const menu = [
  EventList('Taylor Swift LA Concert', 100.00),
  EventList('Micheal Jackson Movie', 200.00),
  EventList('Australia Teens Tech Fair', 400.00),
  EventList('Korea Award Night', 12.00),
  EventList('Broadway Comedy', 20),
];
class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  // THE STATE: quantity ordered for each menu index
  final Map<int, int> _qty = {};

  @override
  void initState() {
    super.initState();
    debugPrint('OrderPage: initState() — runs ONCE');
  }

  @override
  void dispose() {
    debugPrint('OrderPage: dispose() — cleaning up');
    super.dispose();
  }

  double get _total {
    var sum = 0.0;
    _qty.forEach((i, q) => sum += menu[i].price * q);
    return sum;
  }

  void _change(int index, int delta) {
    setState(() {
      final next = (_qty[index] ?? 0) + delta;
      if (next <= 0) {
        _qty.remove(index); // never below zero
      } else {
        _qty[index] = next;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EventTicket - Reserve Now'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear order',
            onPressed: _qty.isEmpty ? null : _clearOrder,
          ),
        ],
      ),
      body: ListView.separated(
        itemCount: menu.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final item = menu[i];
          final q = _qty[i] ?? 0;
          return ListTile(
            title: Text(item.name),
            subtitle: Text('GHS ${item.price.toStringAsFixed(2)}'),
            trailing: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VerticalDivider(
                      width: 32, indent: 8, endIndent: 8),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: q == 0 ? null : () => _change(i, -1),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text('$q',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => _change(i, 1),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TOTAL',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const VerticalDivider(
                  indent: 12, endIndent: 12),
              Text('GHS ${_total.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _clearOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear order?'),
        content: const Text('All quantities will reset to zero.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _qty.clear());
    }
  }
}
