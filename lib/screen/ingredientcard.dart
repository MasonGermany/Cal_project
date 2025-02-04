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
  final CollectionReference _Ingredient =
      FirebaseFirestore.instance.collection("Ingredient");
  final CollectionReference _UseIngredient =
      FirebaseFirestore.instance.collection("UseIngredient");

  final Gramcontroller = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";

  Stream<QuerySnapshot> _getFilteredIngredient() {
    if (_searchText.isEmpty) {
      return _Ingredient.snapshots();
    } else {
      return _Ingredient.where('Ingname', isGreaterThanOrEqualTo: _searchText)
          .where('Ingname', isLessThanOrEqualTo: '$_searchText\uf8ff')
          .snapshots();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "เลือกวัตถุดิบ",
        ),
        centerTitle: true,
        backgroundColor: Colors.white, // แก้ไขเป็นสีขาว
        foregroundColor: Colors.black, // ตัวอักษรเป็นสีดำ
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
                "https://media.discordapp.net/attachments/899981572432887860/1325423593219297351/1.gif?ex=677bbc69&is=677a6ae9&hm=5c7b38b132a2f082ec9a7d34fe47ef2d3a8c8cf05c95f405b12729522b997d4e&=&width=436&height=944"),
            fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: StreamBuilder(
            stream: _getFilteredIngredient(),
            builder:
                (context, AsyncSnapshot<QuerySnapshot> Ingredientsnapshot) {
              if (!Ingredientsnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return Form(
                key: formkey,
                child: Column(
                  children: [
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 300,
                          child: TextFormField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              suffixIcon: const Icon(Icons.search),
                              hintText: "ค้นหาวัตถุดิบ",
                            ),
                            onChanged: (value) {
                              setState(() {
                                _searchText = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 300,
                          child: TextFormField(
                            validator: RequiredValidator(
                                    errorText: "โปรดใส่ปริมาณอาหาร")
                                .call,
                            controller: Gramcontroller,
                            keyboardType:
                                const TextInputType.numberWithOptions(),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              hintText: "ปริมาณของวัตถุดิบ (กรัม)",
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Column(
                      children: [
                        SizedBox(
                          height: 500,
                          child: ListView(
                            shrinkWrap: true,
                            children: Ingredientsnapshot.data!.docs.map((doc) {
                              return Card(
                                elevation: 5,
                                margin: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 5),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  leading: CircleAvatar(
                                    radius: 30,
                                    backgroundColor: const Color(0xFF7CB342),
                                    child: FittedBox(
                                      child: Text(
                                        doc["Ingcalorie"].toString(),
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    "ชื่อวัตถุดิบ : ${doc["Ingname"]}",
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  subtitle: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "โปรตีน : (${doc["Ingprotein"]}) คาร์บ : (${doc["Ingcarb"]}) ไขมัน : (${doc["Ingfat"]})",
                                          style: const TextStyle(fontSize: 13),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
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
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20), // Add space above the button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: 60, // Increased height for the button
                          width: 300,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (context) {
                                return const BuildIngredient();
                              }));
                            },
                            style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF7CB342),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(300)),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 20),
                                textStyle: const TextStyle(fontSize: 18)),
                            child: const Text("สร้างวัตถุดิบของตัวเอง"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
