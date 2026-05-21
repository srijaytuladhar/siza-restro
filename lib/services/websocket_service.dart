import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/order_model.dart';
import '../utils/constants.dart';

class WebSocketService {
  WebSocketChannel? _channel;

  Stream<OrderModel> connect() {
    close();
    final uri = Uri.parse(Constants.wsUrl);
    _channel = WebSocketChannel.connect(uri);
    
    return _channel!.stream.map((event) {
      final dynamic decoded = jsonDecode(event as String);
      return OrderModel.fromJson(decoded as Map<String, dynamic>);
    });
  }

  void close() {
    try {
      _channel?.sink.close();
    } catch (_) {}
    _channel = null;
  }
}
