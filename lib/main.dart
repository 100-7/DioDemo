import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // Try running your application with "flutter run". You'll see the
        // application has a blue toolbar. Then, without quitting the app, try
        // changing the primarySwatch below to Colors.green and then invoke
        // "hot reload" (press "r" in the console where you ran "flutter run",
        // or simply save your changes to "hot reload" in a Flutter IDE).
        // Notice that the counter didn't reset back to zero; the application
        // is not restarted.
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late Dio _dio;
  String _logText = "点击上方按钮开始测试请求...";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initDio();
  }

  void _initDio() {
    _dio = Dio(BaseOptions(
      // baseUrl: "https://httpbin.org",
      baseUrl: "https://www.baidu.com/s?wd=%E5%93%A6&rsv_spt=1&rsv_iqid=0xc197fef40012ff1a&issp=1&f=8&rsv_bp=1&rsv_idx=2&ie=utf-8&tn=68018901_16_pg&rsv_dl=tb_enter&rsv_sug3=12&rsv_sug1=3&rsv_sug7=100&rsv_enter=1&rsv_btype=i&prefixsug=%25E5%2593%25A6&rsp=0&inputT=4591&rsv_sug4=4591",
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));

    _dio.interceptors.add(LogInterceptor(requestHeader: true, responseHeader: true));

    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback = (cert, host, port) => true;
        // client.findProxy = (uri) => 'DIRECT';   // 强制直连，避免代理干扰
        client.connectionFactory = happyEyeballsConnectionFactory;
        return client;
      },
    );


    // _dio.httpClientAdapter = IOHttpClientAdapter(
    //   createHttpClient: () {
    //     final client = HttpClient();
    //
    //     // 关键点：当我们使用竞速直连目标 IP 时，必须明确声明为 DIRECT（直连），
    //     // 否则 Dart 底层如果读到了系统代理环境变量，会错误地将报文组装成绝对路径
    //     // 发送给目标 IP，导致 Cloudflare 等严格 CDN 返回 400 Bad Request。
    //     client.findProxy = (uri) => 'DIRECT';
    //     client.connectionFactory = (uri, proxyHost, proxyPort) async {
    //       assert(proxyHost == null);
    //       assert(proxyPort == null);
    //       final port = proxyPort ?? uri.port;
    //       List<InternetAddress> addresses = await InternetAddress.lookup(uri.host);
    //
    //       ///         var address = InternetAddress("/var/run/docker.sock",
    //       ///             type: InternetAddressType.unix);
    //       /// 解析DNS 数据
    //       print('uri :${uri},port:${uri.port}');
    //       print('解析DNS :${addresses}');
    //       InternetAddress? v4Address;
    //       InternetAddress? v6Address;
    //       for (var addr in addresses) {
    //         if (v4Address == null && addr.type == InternetAddressType.IPv4) v4Address = addr;
    //         if (v6Address == null && addr.type == InternetAddressType.IPv6) v6Address = addr;
    //       }
    //       // Socket socket = await Socket.connect(
    //       //       v4Address!.host,
    //       //       uri.port,
    //       //       timeout: const Duration(seconds: 10),
    //       //     );
    //       // print('socket:${socket}');
    //
    //       // 3. 启动连接任务
    //       // Socket.startConnect 返回的是 Future<ConnectionTask<Socket>>
    //       var address = InternetAddress(v4Address!.address, type: InternetAddressType.IPv4);
    //       final ConnectionTask<Socket> task =await Socket.startConnect(address, port);
    //       task.socket.then((socket) {
    //         // SecureSocket? secureSocket;
    //
    //         // socket.setOption(SocketOption.tcpNoDelay, true);
    //         socket.setOption(SocketOption.tcpNoDelay, true);
    //         if (uri.scheme == 'https') {
    //           SecureSocket.secure(
    //             socket,
    //             host: uri.host,
    //             onBadCertificate: (cert) => true,
    //           );
    //         }
    //         print('>>> Socket 选项已设置: KeepAlive=true');
    //       }).catchError((e) {
    //         print('>>> 设置 Socket 选项失败: $e');
    //       });
    //
    //       // 3. 启动连接任务
    //       // final task = Socket.startConnect(v4Address!.host, uri.port);
    //       // final socket = await task.;
    //       return task;
    //     };
    //     return client;
    //     // return client;
    //   },
    // );


  }

  Future<void> _fireRequest() async {
    setState(() {
      _isLoading = true;
      _logText = "正在发起请求进行竞速...\n(请关注控制台的底层打印输出日志)";
    });

    final stopwatch = Stopwatch()..start();
    try {
      final response = await _dio.get("/get");
      stopwatch.stop();

      setState(() {
        _logText = "✅ 请求成功！\n"
            "业务层最终拿到 HTTP 数据的极速耗时: ${stopwatch.elapsedMilliseconds} 毫秒\n"
            "--------------------------\n"
            "响应数据 (httpbin回声):\n\n"
            "${response.data.toString().substring(0, 100)}...";
      });
    } catch (e) {
      print('发生未知错误:\n$e');
      setState(() {
        _logText = "发生未知错误:\n$e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              icon: _isLoading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.bolt, color: Colors.orangeAccent),
              label: const Text(
                  "发射请求测试！",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
              ),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.black87,
                  foregroundColor: Colors.white
              ),
              onPressed: _isLoading ? null : _fireRequest,
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F6F8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _logText,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<ConnectionTask<Socket>> happyEyeballsConnectionFactory(
      Uri uri,
      String? proxyHost,
      int? proxyPort,
      ) async {
    final host = proxyHost ?? uri.host;
    final port = proxyPort ?? uri.port;

    final addresses = await InternetAddress.lookup(
      host,
      type: InternetAddressType.any,
    );

    if (addresses.isEmpty) {
      throw SocketException('No address found for $host');
    }

    final ipv6 = addresses.where((e) => e.type == InternetAddressType.IPv6).toList();
    final ipv4 = addresses.where((e) => e.type == InternetAddressType.IPv4).toList();

    final ordered = <InternetAddress>[];
    final maxLen = math.max(ipv6.length, ipv4.length);

    // 简化版 Happy Eyeballs：IPv6 / IPv4 交错排队
    for (var i = 0; i < maxLen; i++) {
      if (i < ipv6.length) ordered.add(ipv6[i]);
      if (i < ipv4.length) ordered.add(ipv4[i]);
    }

    final tasks = <ConnectionTask<Socket>>[];
    final completer = Completer<Socket>();

    Object? lastError;
    StackTrace? lastStack;
    var failedCount = 0;
    var finished = false;

    void cancelOthers(ConnectionTask<Socket> winner) {
      for (final task in tasks) {
        if (!identical(task, winner)) {
          task.cancel();
        }
      }
    }

    Future<void> startAttempt(InternetAddress address, Duration delay) async {
      await Future.delayed(delay);
      if (finished) return;

      final task = await Socket.startConnect(address, port);
      tasks.add(task);

      task.socket.then((socket) async {
        // ✅ 在这里打印使用的地址族
        final addrType = socket.remoteAddress.type;
        print('>>> 成功连接：${addrType == InternetAddressType.IPv6 ? "IPv6" : "IPv4"} 地址 ${socket.remoteAddress.address}:$port');

        if (finished) {
          socket.destroy();
          return;
        }

        Socket finalSocket;
        if (uri.scheme == 'https') {
          try {
            final secureSocket = await SecureSocket.secure(
              socket,
              host: uri.host,
              onBadCertificate: (_) => true,
            );
            // ✅ 升级为 SecureSocket 后，同样可以打印（地址不变）
            print('>>> 已升级为 TLS，远端地址类型: ${secureSocket.remoteAddress.type}');
            finalSocket = secureSocket;
          } catch (e) {
            socket.destroy();
            throw e;
          }
        } else {
          finalSocket = socket;
        }

        finished = true;
        cancelOthers(task);
        completer.complete(finalSocket);
      }).catchError((e, st) {
        // 连接失败，记录错误（也可打印失败地址）
        print('>>> 连接失败：${address.type == InternetAddressType.IPv6 ? "IPv6" : "IPv4"} 地址 ${address.address}:$port, 错误: $e');
        failedCount++;
        lastError = e;
        lastStack = st;
        if (!finished && failedCount == ordered.length) {
          completer.completeError(lastError ?? SocketException('Connect failed'), lastStack);
        }
      });
    }

    // 常用竞速间隔：250ms
    for (var i = 0; i < ordered.length; i++) {
      unawaited(startAttempt(ordered[i], Duration(milliseconds: i * 250)));
    }

    return RacingConnectionTask(
      completer.future,
          () {
        for (final task in tasks) {
          task.cancel();
        }
      },
    );
  }




}


class RacingConnectionTask implements ConnectionTask<Socket> {
  RacingConnectionTask(this._socketFuture, this._onCancel);

  final Future<Socket> _socketFuture;
  final void Function() _onCancel;

  @override
  Future<Socket> get socket => _socketFuture;

  @override
  void cancel() => _onCancel();
}