import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';

class Scanscreen extends StatefulWidget {
  const Scanscreen({super.key});

  @override
  State<Scanscreen> createState() => _ScanscreenState();
}

class _ScanscreenState extends State<Scanscreen> {
  Future<void> scanBarcode() async {
    String barcodScan;
    //ควยscanw ไม่ได้
    try {
      barcodScan = await FlutterBarcodeScanner.scanBarcode(
          '#fe0000', 'Cancel', true, ScanMode.BARCODE);
      debugPrint(barcodScan);
    } catch (e) {
      print('เกิดข้อผิดพลาด $e');
    }
    // if (!mounted) return;
    // setState(() {
    //   String _scanbarcodeResult = barcodScan;
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("แสกนบาร์โค้ด"),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.lightBlue,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 200,
            // double.infinity ขยายความกว้างเต็มความกว้างของ widget ที่ครอบไว้
            width: double.infinity,
            child: Container(
              color: const Color.fromARGB(71, 0, 135, 212),
            ),
          ),
          SizedBox(
            child: ElevatedButton(
                onPressed: scanBarcode, child: Text("Scannnnnnnnnn")),
          )
        ],
      ),
    );
  }
}
