import 'package:cal_counting/model/Ingcal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class BuildIngredient extends StatefulWidget {
  const BuildIngredient({super.key});

  @override
  State<BuildIngredient> createState() => _BuildIngredientState();
}

class _BuildIngredientState extends State<BuildIngredient> {
  final formkey = GlobalKey<FormState>();
  final IngredientController = TextEditingController();
  final ProingController = TextEditingController();
  final CarbingtController = TextEditingController();
  final FatingController = TextEditingController();
  final CalingController = TextEditingController();
  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  CollectionReference _Ingredient =
      FirebaseFirestore.instance.collection("Ingredient");

  Ingcal ingcal = Ingcal(
    Ingname: '',
    Ingcalor: 0,
    Ingprotien: 0,
    Ingcarb: 0,
    Ingfat: 0,
  );
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("สร้างวัตถุดิบ"),
        centerTitle: true,
        backgroundColor: Colors.amber,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Form(
              key: formkey,
              child: Column(
                children: [
                  SizedBox(
                    height: 20,
                  ),
                  TextformfieldIng("ชื่อวัตถุดิบ", IngredientController, ""),
                  SizedBox(
                    height: 20,
                  ),
                  SecTextformfield("โปรตีน", ProingController),
                  SizedBox(height: 20),
                  SecTextformfield("คาร์โบไฮเดรต", CarbingtController),
                  SizedBox(height: 20),
                  SecTextformfield("ไขมัน", FatingController),
                  SizedBox(height: 20),
                  SecTextformfield(
                    "แคลอรี่",
                    CalingController,
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () async {
                      if (formkey.currentState!.validate()) {
                        formkey.currentState!.save();
                        var Ingrename = IngredientController.text;
                        var ProIng = ProingController.text;
                        var CarbIng = CarbingtController.text;
                        var FatIng = FatingController.text;
                        var Caling = CalingController.text;
                        Ingcal statement = Ingcal(
                          Ingname: Ingrename,
                          Ingcalor: double.parse(Caling),
                          Ingprotien: double.parse(ProIng),
                          Ingcarb: double.parse(CarbIng),
                          Ingfat: double.parse(FatIng),
                        );
                        await _Ingredient.add({
                          "Ingname": statement.Ingname,
                          "Ingprotein": statement.Ingprotien,
                          "Ingcarb": statement.Ingcarb,
                          "Ingfat": statement.Ingfat,
                          "Ingcalorie": statement.Ingcalor,
                          "Ingamount(g)": "100",
                        });
                        Navigator.pop(context);
                      }
                    },
                    child: Text("บันทึก", style: TextStyle(fontSize: 18)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      padding: EdgeInsets.symmetric(vertical: 15),
                      textStyle:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget TextformfieldIng(
      String label, TextEditingController controller, String errorMessage) {
    return Row(
      children: [
        Expanded(
            child: Text(
          label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        )),
        SizedBox(
          width: 10,
        ),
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
                setState(() {
                  ingcal.Ingname = value!;
                });
              },
            ))
      ],
    );
  }

  Widget SecTextformfield(String label, TextEditingController controller) {
    return Row(
      children: [
        Expanded(
            child: Text(
          label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        )),
        SizedBox(
          width: 10,
        ),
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
                setState(() {
                  if (label == "โปรตีน") {
                    ingcal.Ingprotien = double.parse(value!);
                  } else if (label == "คาร์โบไฮเดรต") {
                    ingcal.Ingcarb = double.parse(value!);
                  } else if (label == "ไขมัน") {
                    ingcal.Ingfat = double.parse(value!);
                  } else if (label == "แคลอรี่") {
                    ingcal.Ingcalor = double.parse(value!);
                  }
                });
              },
            ))
      ],
    );
  }
}
