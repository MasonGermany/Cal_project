import 'package:flutter/material.dart';
import 'package:qrscan/qrscan.dart' as scanner;

class Scanscreen extends StatefulWidget {
  const Scanscreen({super.key});

  @override
  State<Scanscreen> createState() => _ScanscreenState();
}

class _ScanscreenState extends State<Scanscreen> {
  String? scanresult;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Scanbarcode",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: const Color.fromARGB(255, 0, 140, 255),
      ),
      body: Column(
        children: [
          Center(
            child: SizedBox(
              child:
                  IconButton(onPressed: startScan, icon: Icon(Icons.qr_code)),
            ),
          )
        ],
      ),
    );
  }

  startScan() async {
    //อ่านข้อมูลจากบาร์โค้ดแล้วบันทึกลง cameraScanResult
    String? cameraScanResult = await scanner.scan();
    setState(() {
      scanresult = cameraScanResult;
    });
  }
}
