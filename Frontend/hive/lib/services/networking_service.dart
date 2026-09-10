import 'package:network_info_plus/network_info_plus.dart';

class NetworkingService {
  static Future<NetworkingService> init() async {
    return NetworkingService._();
  }

  NetworkingService._();

  Future<String?> getWifiIpAddress() async {
    final info = NetworkInfo();

    try {
      String? wifiIP = await info.getWifiIP();
      return wifiIP;
    } catch (e) {
      return null;
    }
  }
}
