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
  final formkey = GlobalKey<FormState>();
  final TdeeController = TextEditingController();
  final CarbperdayController = TextEditingController();
  final ProperdayController = TextEditingController();
  final FatperdayController = TextEditingController();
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
                    buildTextFieldRow(
                        "ค่า TDEE", TdeeController, "โปรดใส่ข้อมูล"),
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

  Widget buildTextFieldRow(
      String label, TextEditingController controller, String errorMessage) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(
              labelText: label,
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  EdgeInsets.symmetric(vertical: 15, horizontal: 10),
            ),
            validator: (value) => value!.isEmpty ? errorMessage : null,
            onSaved: (value) {
              setState(() {});
            },
          ),
        ),
      ],
    );
  }

  // Helper method to create the input rows
  Widget buildInputRow(String label, TextEditingController controller) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(
              labelText: label,
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  EdgeInsets.symmetric(vertical: 15, horizontal: 10),
            ),
            keyboardType: TextInputType.number,
            onSaved: (value) {
              setState(() {});
            },
          ),
        ),
      ],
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
