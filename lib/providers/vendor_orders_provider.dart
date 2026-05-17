import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum VendorOrderStatus { pending, processing, ready, delivering, delivered, completed, cancelled }

class VendorOrder {
  final String id;
  final String customerName;
  final String date;
  final String time;
  VendorOrderStatus status;
  final int itemsCount;
  final double totalAmount;
  final List<String> items;
  final String paymentMethod;
  final String? riderName;
  final double? riderRating;
  final String? customerId;
  final String? vendorId;
  final String? riderId;

  VendorOrder({
    required this.id,
    required this.customerName,
    required this.date,
    required this.time,
    required this.status,
    required this.itemsCount,
    required this.totalAmount,
    required this.items,
    required this.paymentMethod,
    this.riderName,
    this.riderRating,
    this.customerId,
    this.vendorId,
    this.riderId,
  });

  factory VendorOrder.fromMap(Map<String, dynamic> map) {
    return VendorOrder(
      id: map['id'] ?? '',
      customerName: map['customerName'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      status: VendorOrderStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => VendorOrderStatus.pending,
      ),
      itemsCount: map['itemsCount'] ?? 0,
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      items: List<String>.from(map['items'] ?? []),
      paymentMethod: map['paymentMethod'] ?? 'COD',
      riderName: map['riderName'],
      riderRating: (map['riderRating'] ?? 0).toDouble(),
      customerId: map['customerId'],
      vendorId: map['vendorId'],
      riderId: map['riderId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'date': date,
      'time': time,
      'status': status.toString().split('.').last,
      'itemsCount': itemsCount,
      'totalAmount': totalAmount,
      'items': items,
      'paymentMethod': paymentMethod,
      'riderName': riderName,
      'riderRating': riderRating,
      'customerId': customerId,
      'vendorId': vendorId,
      'riderId': riderId,
    };
  }
}

class VendorOrdersProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<VendorOrder> _orders = [];
  bool _isLoading = false;

  List<VendorOrder> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> fetchOrders() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _orders = [];
        return;
      }

      final snapshot = await _firestore.collection('orders').where(
        Filter.or(
          Filter('vendorId', isEqualTo: user.uid),
          Filter('customerId', isEqualTo: user.uid),
          Filter('riderId', isEqualTo: user.uid),
        )
      ).get();
      
      _orders = snapshot.docs.map((doc) => VendorOrder.fromMap(doc.data())).toList();
    } catch (e) {
      debugPrint('Error fetching orders: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<VendorOrder>> getOrdersStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore.collection('orders').where(
      Filter.or(
        Filter('vendorId', isEqualTo: user.uid),
        Filter('customerId', isEqualTo: user.uid),
        Filter('riderId', isEqualTo: user.uid),
      )
    ).snapshots().map((snapshot) {
      final orders = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; // ensure ID is set from doc id if missing
        return VendorOrder.fromMap(data);
      }).toList();
      
      orders.sort((a, b) {
        final dateTimeA = '${a.date} ${a.time}';
        final dateTimeB = '${b.date} ${b.time}';
        return dateTimeB.compareTo(dateTimeA);
      });
      
      return orders;
    });
  }

  Future<void> updateOrderStatus(String id, VendorOrderStatus newStatus, {String? riderName, String? riderId}) async {
    try {
      final Map<String, dynamic> data = {
        'status': newStatus.toString().split('.').last,
      };
      if (riderName != null) {
        data['riderName'] = riderName;
        data['riderRating'] = 4.5;
      }
      if (riderId != null) {
        data['riderId'] = riderId;
      }
      await _firestore.collection('orders').doc(id).update(data);

      try {
        final doc = await _firestore.collection('orders').doc(id).get();
        if (!doc.exists) return;
        final order = VendorOrder.fromMap(doc.data()!..['id'] = id);
        if (newStatus == VendorOrderStatus.delivered) {
          if (order.customerId != null) {
            await _firestore.collection('notifications').add({
              'userId': order.customerId,
              'title': 'Order Arrived! 🎉',
              'message': 'Your order ${order.id} has been delivered. Please tap "Order Received" to confirm.',
              'type': 'order',
              'isRead': false,
              'timestamp': FieldValue.serverTimestamp(),
            });
          }
        } else if (newStatus == VendorOrderStatus.completed) {
          if (order.vendorId != null) {
            await _firestore.collection('notifications').add({
              'userId': order.vendorId,
              'title': 'Order Received ✅',
              'message': 'Customer ${order.customerName} confirmed receipt of order ${order.id}.',
              'type': 'payment',
              'isRead': false,
              'timestamp': FieldValue.serverTimestamp(),
            });
          }
        } else if (newStatus == VendorOrderStatus.processing) {
          if (order.customerId != null) {
            await _firestore.collection('notifications').add({
              'userId': order.customerId,
              'title': 'Order Accepted! 🛍️',
              'message': 'Your order ${order.id} has been accepted by the vendor and the item is ready for pickup.',
              'type': 'order',
              'isRead': false,
              'timestamp': FieldValue.serverTimestamp(),
            });
          }
        } else if (newStatus == VendorOrderStatus.delivering) {
          if (order.customerId != null) {
            await _firestore.collection('notifications').add({
              'userId': order.customerId,
              'title': 'Out for Delivery! 🛵',
              'message': 'A rider has picked up your order ${order.id} and is now heading your way.',
              'type': 'order',
              'isRead': false,
              'timestamp': FieldValue.serverTimestamp(),
            });
          }
        }
      } catch (e) {
        debugPrint('Could not create notification: $e');
      }

      await fetchOrders();
    } catch (e) {
      debugPrint('Error updating order status: $e');
    }
  }

  Future<bool> placeOrder(VendorOrder order) async {
    try {
      await _firestore.collection('orders').doc(order.id).set(order.toMap());
      return true;
    } catch (e) {
      debugPrint('Error placing order: $e');
      return false;
    }
  }

  Future<void> acceptOrder(String id) async {
    try {
      await updateOrderStatus(id, VendorOrderStatus.delivering);
    } catch (e) {
      debugPrint('Error accepting order: $e');
    }
  }
}
