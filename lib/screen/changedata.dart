import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';

class Changedata extends StatefulWidget {
  const Changedata({super.key});

  @override
  State<Changedata> createState() => _ChangedataState();
}

class _ChangedataState extends State<Changedata> {
  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  CollectionReference _userdata =
      FirebaseFirestore.instance.collection("Userdata");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("แก้ไขข้อมูล"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
          stream: _userdata.snapshots(),
          builder: (context, AsyncSnapshot<QuerySnapshot> userdatasnapshot) {
            if (!userdatasnapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(),
              );
            }
            return Column(
              children: [
                Form(
                    child: Column(
                  children: [
                    SizedBox(
                      height: 10,
                    ),
                    SizedBox(
                      height: 40,
                      width: 300,
                    )
                  ],
                ))
              ],
            );
          }),
    );
  }
}

Widget _Textlabel(String label) {
  return Text(
    label,
    style: TextStyle(fontSize: 18),
  );
}

//widget Textformfield ที่กรอกได้เฉพาะตัวเลข
Widget _FormfiedNum({required TextEditingController controller}) {
  return TextFormField(
    validator: RequiredValidator(errorText: ""),
    keyboardType: TextInputType.numberWithOptions(),
    controller: controller,
    decoration: InputDecoration(
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
  );
}

//widget Textformfield ที่กรอกได้ทั้งตัวอักษรและตัวเลข
Widget _FormfiedText({required TextEditingController controller}) {
  return TextFormField(
    validator: RequiredValidator(errorText: ""),
    controller: controller,
    decoration: InputDecoration(
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
  );
}
