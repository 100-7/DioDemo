import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/cupertino.dart';

class CustomHttpClientAdapter implements HttpClientAdapter {
  final HttpClientAdapter _defaultAdapter = DefaultHttpClientAdapter();

  @override
  Future<ResponseBody> fetch(
      RequestOptions options,
      Stream<Uint8List>? requestStream,
      Future? cancelFuture,
      ) async {
    final timings = <String, num>{};

    // 记录开始时间
    final startTime = DateTime.now();

    // DNS解析开始时间
    final dnsStartTime = DateTime.now();

    // 创建HttpClient
    final httpClient = HttpClient();
    httpClient.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;

    // 解析DNS
    final uri = options.uri;
    List<InternetAddress> addresses = await InternetAddress.lookup(uri.host);

    /// 解析DNS 数据
    print('解析DNS :${addresses}');
    InternetAddress? v4Address;
    InternetAddress? v6Address;

    for (var addr in addresses) {
      if (v4Address == null && addr.type == InternetAddressType.IPv4) v4Address = addr;
      if (v6Address == null && addr.type == InternetAddressType.IPv6) v6Address = addr;
    }
    // DNS解析结束时间
    final dnsEndTime = DateTime.now();
    final dnsTime = dnsEndTime.difference(dnsStartTime).inMilliseconds;

    // TCP连接开始时间
    final tcpStartTime = DateTime.now();
    // Socket socket;
    // if(addresses.length == 1){
    //   Socket socket = await Socket.connect(
    //     addresses.first,
    //     uri.port,
    //     timeout: const Duration(seconds: 10),
    //   );
    // }else{
    //   debugPrint(">> 开始 IPv4 与 IPv6 底层 TCP 竞速比赛！ <<");
    //           final raceStopwatch = Stopwatch()..start();
    //           final tasks = <ConnectionTask<Socket>>[];
    //           for (var addr in addresses) {
    //             Socket.connect(addr, uri.port).then((task) {
    //               tasks.add(task);
    //               task.socket.then((socket) {
    //                 if (!completer.isCompleted) {
    //                   raceStopwatch.stop();
    //                   debugPrint("✓ 竞速胜利者出炉! 协议类型: ${addr.type.name}, 建立 TCP 耗时: ${raceStopwatch.elapsedMilliseconds} ms");
    //                   completer.complete(task);
    //                   for (var t in tasks) {
    //                     if (t != task) t.cancel();
    //                   }
    //                 } else {
    //                   debugPrint("✘ 竞速落败者被清理: ${addr.type.name} 被销毁");
    //                   socket.destroy();
    //                   task.cancel();
    //                 }
    //               }).catchError((error) {
    //                 // failCount++;
    //                 // debugPrint("报错: ${addr.type.name} Socket 连接抛出异常");
    //                 // if (failCount == targets.length && !completer.isCompleted) {
    //                 //   raceStopwatch.stop();
    //                 //   completer.completeError(error);
    //                 // }
    //               });
    //             }).catchError((error) {
    //               // failCount++;
    //               // debugPrint("报错: ${addr.type.name} startConnect 抛出异常");
    //               // if (failCount == targets.length && !completer.isCompleted) {
    //               //   raceStopwatch.stop();
    //               //   completer.completeError(error);
    //               // }
    //             });
    //           }
    // }
    Socket socket = await Socket.connect(
      addresses.first,
      uri.port,
      timeout: const Duration(seconds: 10),
    );

    // TCP连接结束时间
    final tcpEndTime = DateTime.now();
    final tcpTime = tcpEndTime.difference(tcpStartTime).inMilliseconds;

    // SSL握手开始时间（如果是HTTPS）
    final sslStartTime = DateTime.now();
    SecureSocket? secureSocket;
    if (uri.scheme == 'https') {
      secureSocket = await SecureSocket.secure(
        socket,
        host: uri.host,
        onBadCertificate: (cert) => true,
      );
    }
    // SSL握手结束时间
    final sslEndTime = DateTime.now();
    final sslTime = sslEndTime.difference(sslStartTime).inMilliseconds;
    // 首包时间开始记录
    final firstPacketStartTime = DateTime.now();
    // 使用默认适配器发送请求
    final response = await _defaultAdapter.fetch(
      options,
      requestStream,
      cancelFuture,
    );
    // 首包时间结束记录
    final firstPacketEndTime = DateTime.now();
    final firstPacketTime =
        firstPacketEndTime.difference(firstPacketStartTime).inMilliseconds;
    // 总耗时
    final totalTime = DateTime.now().difference(startTime).inMilliseconds;

    // 打印统计信息
    timings['dns'] = dnsTime;
    timings['tcp'] = tcpTime;
    timings['ssl'] = sslTime;
    timings['first_packet'] = firstPacketTime;
    timings['totalTime'] = totalTime;

    print('DNS解析耗时: $dnsTime ms');
    print('TCP三次握手耗时: $tcpTime ms');
    print('SSL握手耗时: $sslTime ms');
    print('首包时间: $firstPacketTime ms');
    print('总耗时: $totalTime ms');

    // 将耗时数据存入请求配置的 extra 字段
    options.extra.addAll(timings);

    print('object:$timings');
    return response;
  }

  @override
  void close({bool force = false}) {
    _defaultAdapter.close(force: force);
  }
}

