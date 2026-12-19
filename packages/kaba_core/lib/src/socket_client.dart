import 'package:socket_io_client/socket_io_client.dart' as io;

abstract final class RealtimeRooms {
  static String zone(String zoneId) => 'zone:$zoneId';
  static String order(String orderId) => 'order:$orderId';
  static const global = 'zones:all';
}

/// Client Socket.IO de base. La connexion est paresseuse : [connect] ouvre le socket.
class KabaSocketClient {
  KabaSocketClient({required this.url});

  final String url;
  io.Socket? _socket;

  bool get isConnected => _socket?.connected ?? false;

  void connect({required String accessToken}) {
    disconnect();
    _socket = io.io(
      url,
      io.OptionBuilder()
          .setTransports(const ['websocket'])
          .disableAutoConnect()
          .setAuth({'token': accessToken})
          .build(),
    );
    _socket!.connect();
  }

  void subscribeZone(String zoneId) {
    _socket?.emit('join', {'room': RealtimeRooms.zone(zoneId)});
  }

  void subscribeOrder(String orderId) {
    _socket?.emit('join', {'room': RealtimeRooms.order(orderId)});
  }

  void disconnect() {
    final socket = _socket;
    _socket = null;
    socket?.disconnect();
    socket?.dispose();
  }
}
