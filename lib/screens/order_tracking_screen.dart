import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/order_model.dart';
import '../providers/booking_provider.dart';
import '../providers/order_provider.dart';

class OrderTrackingScreen extends ConsumerStatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  ConsumerState<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  final Map<int, bool> _expandedMockControls = {};

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider).activeBooking;
    final orderState = ref.watch(orderProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16161E),
        elevation: 0,
        title: Text(
          'Track Your Orders',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: () {
              if (booking != null) {
                ref.read(orderProvider.notifier).fetchOrders(booking.id);
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: booking == null
          ? Center(
              child: Text(
                'No active booking found.',
                style: GoogleFonts.outfit(color: Colors.white38),
              ),
            )
          : orderState.isLoading && orderState.orders.isEmpty
              ? const Center(child: CircularProgressIndicator(color: Colors.amber))
              : orderState.orders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.receipt_long_outlined, size: 64, color: Colors.white24),
                          const SizedBox(height: 16),
                          Text(
                            'No orders placed yet',
                            style: GoogleFonts.outfit(color: Colors.white54, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your orders will show up here once placed.',
                            style: GoogleFonts.outfit(color: Colors.white30, fontSize: 12),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: orderState.orders.length,
                      itemBuilder: (context, index) {
                        final order = orderState.orders[index];
                        return _buildOrderTrackingCard(context, ref, order);
                      },
                    ),
    );
  }

  Widget _buildOrderTrackingCard(BuildContext context, WidgetRef ref, OrderModel order) {
    final showMock = _expandedMockControls[order.id] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF16161E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header: Order Number, Cost and Dropdown Trigger
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.id}',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${order.items.length} items  •  \$${order.totalAmount.toStringAsFixed(2)}',
                      style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38),
                    ),
                  ],
                ),
                
                // Demo control button
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _expandedMockControls[order.id] = !showMock;
                    });
                  },
                  icon: Icon(
                    showMock ? Icons.expand_less_rounded : Icons.construction_rounded,
                    size: 14,
                    color: Colors.amber,
                  ),
                  label: Text(
                    showMock ? 'Hide Control' : 'Simulate Kitchen',
                    style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.amber),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.amber.withOpacity(0.3)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Kitchen Admin Simulator Control Drawer
          if (showMock)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.02),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withOpacity(0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DEMO: SIMULATE KITCHEN ACTIONS',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildMockStatusButton(ref, order.id, OrderStatus.PENDING, 'Pending', Colors.grey),
                      const SizedBox(width: 8),
                      _buildMockStatusButton(ref, order.id, OrderStatus.PREPARING, 'Prepare', Colors.blue),
                      const SizedBox(width: 8),
                      _buildMockStatusButton(ref, order.id, OrderStatus.READY, 'Ready', Colors.orange),
                      const SizedBox(width: 8),
                      _buildMockStatusButton(ref, order.id, OrderStatus.SERVED, 'Serve', const Color(0xFF2ECC71)),
                    ],
                  ),
                ],
              ),
            ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Divider(color: Colors.white10),
          ),

          // Stepper Timeline Status Tracker
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildTimelineStep(
                  'Order Received', 
                  'We have received your order and sent it to the kitchen.', 
                  isActive: _isStepActive(order.status, OrderStatus.PENDING),
                  isCompleted: _isStepCompleted(order.status, OrderStatus.PENDING),
                  isFirst: true,
                ),
                _buildTimelineStep(
                  'Preparing in Kitchen', 
                  'Chef is preparing your fresh meal now.', 
                  isActive: _isStepActive(order.status, OrderStatus.PREPARING),
                  isCompleted: _isStepCompleted(order.status, OrderStatus.PREPARING),
                ),
                _buildTimelineStep(
                  'Ready to Serve', 
                  'Your food is ready! A server will bring it shortly.', 
                  isActive: _isStepActive(order.status, OrderStatus.READY),
                  isCompleted: _isStepCompleted(order.status, OrderStatus.READY),
                ),
                _buildTimelineStep(
                  'Served', 
                  'Enjoy your delicious meal!', 
                  isActive: _isStepActive(order.status, OrderStatus.SERVED),
                  isCompleted: _isStepCompleted(order.status, OrderStatus.SERVED),
                  isLast: true,
                ),
              ],
            ),
          ),
          
          // Order Summary Items (Accordion style details)
          ExpansionTile(
            title: Text(
              'View Order Details',
              style: GoogleFonts.outfit(fontSize: 13, color: Colors.white54, fontWeight: FontWeight.w500),
            ),
            iconColor: Colors.amber,
            collapsedIconColor: Colors.white38,
            children: [
              ...order.items.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${item.quantity}x  ${item.menuItemName}',
                        style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13),
                      ),
                      Text(
                        '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                        style: GoogleFonts.outfit(color: Colors.white38, fontSize: 13),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMockStatusButton(
    WidgetRef ref, 
    int orderId, 
    OrderStatus status, 
    String label, 
    Color color
  ) {
    return Expanded(
      child: InkWell(
        onTap: () {
          ref.read(orderProvider.notifier).mockKitchenStatusUpdate(orderId, status);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  bool _isStepActive(OrderStatus current, OrderStatus step) {
    return current == step;
  }

  bool _isStepCompleted(OrderStatus current, OrderStatus step) {
    const list = [OrderStatus.PENDING, OrderStatus.PREPARING, OrderStatus.READY, OrderStatus.SERVED];
    return list.indexOf(current) >= list.indexOf(step);
  }

  Widget _buildTimelineStep(
    String title, 
    String subtitle, {
    required bool isActive, 
    required bool isCompleted,
    bool isFirst = false,
    bool isLast = false,
  }) {
    final dotColor = isActive
        ? Colors.amber
        : isCompleted
            ? Colors.amber.withOpacity(0.6)
            : Colors.white12;
            
    final titleColor = isActive 
        ? Colors.white 
        : isCompleted 
            ? Colors.white70 
            : Colors.white30;
            
    final subColor = isActive 
        ? Colors.white70 
        : isCompleted 
            ? Colors.white38 
            : Colors.white24;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stepper dots and connector lines
        Column(
          children: [
            // Upper line
            Container(
              width: 2,
              height: 16,
              color: isFirst ? Colors.transparent : Colors.amber.withOpacity(isCompleted ? 0.6 : 0.05),
            ),
            // Middle Dot
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: isActive ? 16 : 10,
              height: isActive ? 16 : 10,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                border: isActive ? Border.all(color: Colors.amber[200]!, width: 2) : null,
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        )
                      ]
                    : null,
              ),
            ),
            // Lower line
            Container(
              width: 2,
              height: 32,
              color: isLast ? Colors.transparent : Colors.amber.withOpacity(isCompleted && !isActive ? 0.6 : 0.05),
            ),
          ],
        ),
        const SizedBox(width: 20),
        
        // Text details
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: subColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
