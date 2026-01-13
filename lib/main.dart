import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late final WebViewController _controller;
  int totalFromJS = 0;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'FlutterChannel',
        onMessageReceived: (JavaScriptMessage message) {
          final v = int.tryParse(message.message.trim()) ?? 0;
          setState(() {
            totalFromJS = v;
          });
        },
      )
      ..loadHtmlString(htmlContent);
  }

  Future<void> _sendPlus100() async {
    final newTotal = totalFromJS + 100;
    await _controller.runJavaScript('updateTotalFromFlutter($newTotal)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WebView JS Example')),
      body: Column(
        children: [
          Expanded(child: WebViewWidget(controller: _controller)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFFEFEFEF),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Received from JS: $totalFromJS'),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _sendPlus100,
                    child: const Text('Send +100 total from Flutter to JS'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const String htmlContent = '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>My Cart</title>
  <style>
    body { font-family: -apple-system, Arial, sans-serif; padding: 16px; }
    h1 { font-size: 28px; margin: 8px 0 16px; }
    .row { display: flex; align-items: center; justify-content: space-between; padding: 10px 12px; border: 1px solid #e6e6e6; border-radius: 10px; margin-bottom: 10px; }
    .name { font-size: 14px; }
    .btn { padding: 6px 14px; font-size: 12px; border-radius: 10px; border: 1px solid #d9d9d9; background: #f4f4f4; }
    .cartTitle { font-weight: 700; font-size: 18px; margin-top: 18px; }
    .totalLabel { margin-top: 8px; font-size: 12px; color: #444; }
    .totalValue { margin-top: 6px; font-size: 12px; }
  </style>
</head>
<body>
  <h1>My Cart</h1>

  <div class="row">
    <div class="name">Apple - \$30</div>
    <button class="btn" onclick="addItem(30)">Add</button>
  </div>

  <div class="row">
    <div class="name">Banana - \$20</div>
    <button class="btn" onclick="addItem(20)">Add</button>
  </div>

  <div class="row">
    <div class="name">Orange - \$25</div>
    <button class="btn" onclick="addItem(25)">Add</button>
  </div>

  <div class="row">
    <div class="name">Milk - \$45</div>
    <button class="btn" onclick="addItem(45)">Add</button>
  </div>

  <div class="row">
    <div class="name">Bread - \$35</div>
    <button class="btn" onclick="addItem(35)">Add</button>
  </div>

  <div class="cartTitle">Cart</div>
  <div class="totalLabel">Total:</div>
  <div class="totalValue" id="total">\$0</div>

  <script>
    var total = 0;

    function renderTotal() {
      document.getElementById('total').innerText = '\$' + total;
    }

    function sendTotalToFlutter() {
      if (window.FlutterChannel && window.FlutterChannel.postMessage) {
        window.FlutterChannel.postMessage(String(total));
      }
    }

    function addItem(price) {
      total += price;
      renderTotal();
      sendTotalToFlutter();
    }

    function updateTotalFromFlutter(newTotal) {
      var v = parseInt(newTotal);
      if (isNaN(v)) v = 0;
      total = v;
      renderTotal();
      sendTotalToFlutter();
      return total;
    }

    renderTotal();
    sendTotalToFlutter();
  </script>
</body>
</html>
''';