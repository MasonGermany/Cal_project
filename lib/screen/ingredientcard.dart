import 'package:cal_counting/screen/buildingre.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';

class Ingredientcard extends StatefulWidget {
  final String menuName;
  const Ingredientcard({super.key, required this.menuName});

  @override
  State<Ingredientcard> createState() => _IngredientcardState();
}

class _IngredientcardState extends State<Ingredientcard> {
  final formkey = GlobalKey<FormState>();
  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  CollectionReference _Ingredient =
      FirebaseFirestore.instance.collection("Ingredient");
  CollectionReference _UseIngredient =
      FirebaseFirestore.instance.collection("UseIngredient");

  final Gramcontroller = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";
  Stream<QuerySnapshot> _getFilteredIngredient() {
    if (_searchText.isEmpty) {
      //ถ้าคำค้นหาว่าให้แสดงทั้งหมด
      return _Ingredient.snapshots();
    } else {
      //กรองคำค้นหาที่พิมพ์
      return _Ingredient.where('Ingname', isGreaterThanOrEqualTo: _searchText)
          .where('Ingname', isLessThanOrEqualTo: _searchText + '\uf8ff')
          .snapshots();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "เลือกวัตถุดิบ",
        ),
        centerTitle: true,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder(
          stream: _getFilteredIngredient(),
          builder: (context, AsyncSnapshot<QuerySnapshot> Ingredientsnapshot) {
            if (!Ingredientsnapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(),
              );
            }

            return Form(
              key: formkey,
              child: Column(
                children: [
                  SizedBox(
                    height: 15,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 300,
                        child: TextFormField(
                          controller: _searchController,
                          decoration: InputDecoration(
                              border: OutlineInputBorder(),
                              suffixIcon: Icon(Icons.search),
                              hintText: "ค้นหาวัตถุดิบ"),
                          onChanged: (value) {
                            setState(() {
                              _searchText = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 300,
                        child: TextFormField(
                          validator: RequiredValidator(
                              errorText: "โปรดใส่ปริมาณอาหาร"),
                          controller: Gramcontroller,
                          keyboardType: TextInputType.numberWithOptions(),
                          decoration: InputDecoration(
                              border: OutlineInputBorder(),
                              hintText: "ปริมาณของวัตถุดิบ (กรัม)"),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: ListView(
                        shrinkWrap: true,
                        children: Ingredientsnapshot.data!.docs.map((doc) {
                          return Card(
                            elevation: 5,
                            margin: EdgeInsets.symmetric(
                                vertical: 8, horizontal: 5),
                            child: ListTile(
                                contentPadding:
                                    EdgeInsets.symmetric(horizontal: 10),
                                leading: CircleAvatar(
                                  radius: 30,
                                  child: FittedBox(
                                    child: Text(doc["Ingcalorie"].toString()),
                                  ),
                                ),
                                title:
                                    Text("ชื่อวัตถุดิบ : ${doc["Ingname"]} "),
                                subtitle: Row(
                                  children: [
                                    Expanded(
                                        child: Text(
                                      "โปรตีน : (${doc["Ingprotein"]}) คาร์บ : (${doc["Ingcarb"]}) ไขมัน : (${doc["Ingfat"]})",
                                      style: TextStyle(fontSize: 13),
                                      overflow: TextOverflow.ellipsis,
                                    ))
                                  ],
                                ),
                                onTap: () async {
                                  var totalgram = Gramcontroller.text;
                                  double totalInprotein =
                                      (double.parse(totalgram) / 100) *
                                          doc["Ingprotein"];
                                  double totalIncarb =
                                      (double.parse(totalgram) / 100) *
                                          doc["Ingcarb"];
                                  double totalfat =
                                      (double.parse(totalgram) / 100) *
                                          doc["Ingfat"];
                                  double totalIncalorie =
                                      (double.parse(totalgram) / 100) *
                                          doc["Ingcalorie"];

                                  await _UseIngredient.add({
                                    "Ingname": doc["Ingname"],
                                    "Ingprotein": totalInprotein,
                                    "Ingcarb": totalIncarb,
                                    "Ingfat": totalfat,
                                    "Ingcalorie": totalIncalorie,
                                    "Ingamount(g)": totalgram,
                                  });
                                  Navigator.pop(
                                    context,
                                    widget.menuName,
                                  );
                                }),
                          );
                        }).toList()),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(context,
                                MaterialPageRoute(builder: (context) {
                              return BuildIngredient();
                            }));
                          },
                          child: Text("สร้างวัตถุดิบของตัวเอง"),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.white),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            );
          }),
    );
  }
}
