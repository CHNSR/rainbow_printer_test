import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_thermal_printer/flutter_thermal_printer.dart';
import 'package:flutter_thermal_printer/utils/printer.dart';

class PrintterPage extends StatefulWidget {
  const PrintterPage({super.key});

  @override
  State<PrintterPage> createState() => _PrintterPageState();
}

class _PrintterPageState extends State<PrintterPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final _flutterTMPT = FlutterThermalPrinter.instance;
  List<Printer> printer = [];
  StreamSubscription<List<Printer>>? _devicesStreamSubscription;

  void startScan() async {
    _devicesStreamSubscription?.cancel();
    await _flutterTMPT.getPrinters(
      connectionTypes: [ConnectionType.USB, ConnectionType.BLE],
    );
    _devicesStreamSubscription = _flutterTMPT.devicesStream.listen((
      List<Printer> event,
    ) {
      setState(() {
        printer = event;
        printer.removeWhere(
          (element) =>
              element.name == null ||
              element.name == '' ||
              element.name!.toLowerCase().contains("print") == false,
        );
      });
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _flutterTMPT.bleConfig = const BleConfig(
        connectionStabilizationDelay: Duration(seconds: 3),
      );
      startScan();
    });
  }

  stopScan() {
    _flutterTMPT.stopScan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plugin example app'),
        backgroundColor: Colors.amber,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Test Printer", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextFormField(
              controller: nameController,
              decoration: InputDecoration(labelText: "ชื่อสินค้า"),
            ),

            SizedBox(height: 12),

            TextFormField(
              controller: priceController,
              decoration: InputDecoration(labelText: "ราคา"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),

            Divider(),
            SizedBox(height: 22),
            ElevatedButton(
              onPressed: () async {
                final service = FlutterThermalPrinterNetwork(
                  "192.168.2.106", // 🔁 ใส่ IP ของคุณ
                  port: 9100,
                );

                await service.connect();

                final bytes = await generateReceipt();

                await service.printTicket(bytes);

                await service.disconnect();
              },
              child: Text("Print"),
            ),
          ],
        ),
      ),
    );
  }

  Future<List<int>> generateReceipt() async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);

    List<int> bytes = [];

    final name = nameController.text;
    final price = priceController.text;

    bytes += generator.text(
      'RECEIPT',
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
      ),
    );

    bytes += generator.hr();

    bytes += generator.row([
      PosColumn(text: name, width: 6),
      PosColumn(
        text: price,
        width: 6,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    bytes += generator.hr();

    bytes += generator.text(
      'Thank you!',
      styles: const PosStyles(align: PosAlign.center),
    );

    bytes += generator.cut();

    return bytes;
  }
}
