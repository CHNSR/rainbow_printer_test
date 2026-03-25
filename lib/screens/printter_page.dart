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
          ],
        ),
      ),
    );
  }
}
