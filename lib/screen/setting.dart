import 'package:flutter/material.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("ตั้งค่าแอป"),
        centerTitle: true,
        leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(Icons.home)),
        backgroundColor: Colors.amber,
      ),
      body: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 100,
            child: Card(
              color: Colors.amber,
              child: Text(
                "แก้ไขข้อมูล",
                style: TextStyle(fontSize: 30),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 100,
            child: Card(
              color: Colors.amber,
              child: Text(
                "ออกจากระบบ",
                style: TextStyle(fontSize: 30),
              ),
            ),
          )
        ],
      ),
    );
  }
}
