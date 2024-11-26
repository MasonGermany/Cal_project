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
    String barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
      '#ff6666', // สีของปุ่ม Cancel
      'Cancel', // ข้อความของปุ่ม Cancel
      true, // เปิดปิดการใช้งาน Flash
      ScanMode.BARCODE,
    );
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
