import 'package:cal_counting/screen/changedata.dart';
import 'package:cal_counting/screen/home.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingScreen extends StatefulWidget {
  final String userEmail;
  const SettingScreen({super.key, required this.userEmail});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final auth = FirebaseAuth.instance;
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
            child: InkWell(
              child: const Card(
                color: Colors.amber,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "แก้ไขข้อมูล",
                      style: TextStyle(fontSize: 30),
                    ),
                  ],
                ),
              ),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            Changedata(userEmail: widget.userEmail)));
              },
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 100,
            child: InkWell(
              child: const Card(
                color: Colors.amber,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "ออกจากระบบ",
                      style: TextStyle(fontSize: 30),
                    ),
                  ],
                ),
              ),
              onTap: () {
                auth.signOut().then((value) {
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (context) => HomeScreen()));
                });
              },
            ),
          )
        ],
      ),
    );
  }
}
