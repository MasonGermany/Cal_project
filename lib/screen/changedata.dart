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
  late TextEditingController TdeeController;
  late TextEditingController CarbperdayController;
  late TextEditingController ProperdayController;
  late TextEditingController FatperdayController;

  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  CollectionReference _userdata =
      FirebaseFirestore.instance.collection("Userdata");
  void initState() {
    super.initState();
    TdeeController = TextEditingController();
    CarbperdayController = TextEditingController();
    ProperdayController = TextEditingController();
    FatperdayController = TextEditingController();
  }

  void dispose() {
    TdeeController.dispose();
    CarbperdayController.dispose();
    ProperdayController.dispose();
    FatperdayController.dispose();
  }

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
            double oldTdee = 0;
            double oldCarb = 0;
            double oldPro = 0;
            double oldFat = 0;
            userdatasnapshot.data!.docs.forEach((doc) {
              oldTdee = doc["tdee"];
              oldCarb = doc["Carbo_perday"];
              oldPro = doc["protein_perday"];
              oldFat = doc["Fat_perday"];
            });
            TdeeController.text = oldTdee.toString();
            CarbperdayController.text = oldCarb.toStringAsFixed(2);
            ProperdayController.text = oldPro.toStringAsFixed(2);
            FatperdayController.text = oldFat.toStringAsFixed(2);
            return Column(
              children: [
                Form(
                    child: Column(
                  children: [
                    SizedBox(
                      height: 20,
                    ),
                    buildTextFieldRow(
                        "ค่า TDEE", TdeeController, "โปรดใส่ข้อมูล"),
                    SizedBox(
                      height: 10,
                    ),
                    buildTextFieldRow(
                        "คาร์บโบไฮเดรต", CarbperdayController, "โปรดใส่ข้อมูล"),
                    SizedBox(
                      height: 10,
                    ),
                    buildTextFieldRow(
                        "โปรตีน", ProperdayController, "โปรดใส่ข้อมูล"),
                    SizedBox(
                      height: 10,
                    ),
                    buildTextFieldRow(
                        "ไขมัน", FatperdayController, "โปรดใส่ข้อมูล"),
                    SizedBox(
                      height: 20,
                    ),
                    SizedBox(
                      width: 300,
                      child: FloatingActionButton(
                          onPressed: () async {
                            if (formkey.currentState!.validate()) {
                              formkey.currentState!.save();
                              try {
                                await _userdata
                                    //ติดปัญหาตรงนี้ๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆๆ
                                    .doc("email")
                                    .update({
                                  "tdee": double.parse(TdeeController.text),
                                  "Carbo_perday":
                                      double.parse(CarbperdayController.text),
                                  "protein_perday":
                                      double.parse(ProperdayController.text),
                                  "Fat_perday":
                                      double.parse(FatperdayController.text),
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("แก้ไขข้อมูลสำเร็จ")),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("เกิดข้อผิดพลาด: $e")),
                                );
                              }
                            }
                          },
                          child: Text(
                            "แก้ไขข้อมูล",
                            style: TextStyle(fontSize: 18),
                          )),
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
