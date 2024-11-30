import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';

class Scanscreen extends StatefulWidget {
  const Scanscreen({super.key});

  @override
  State<Scanscreen> createState() => _ScanscreenState();
}

class _ScanscreenState extends State<Scanscreen> {
  String _scanBarcodeResult = "ผลลัพธ์ที่สแกนจะแสดงตรงนี้";
  Future<void> Scanbarcode() async {
    String barcodeScanRes;
    try {
      barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
        '#ff6666',
        'Cancel',
        true,
        ScanMode.BARCODE,
      );
      debugPrint(barcodeScanRes);
    } on PlatformException {
      barcodeScanRes = 'มีปัญหา';
    }
    if (!mounted) return;
    setState(() {
      _scanBarcodeResult = barcodeScanRes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("sigma"),
      ),
      body: Column(
        children: [
          SizedBox(
            child: ElevatedButton(onPressed: Scanbarcode, child: Text("Scan")),
          ),
          SizedBox(
            child: Text(_scanBarcodeResult),
          )
        ],
      ),
    );
  }
}
