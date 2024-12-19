import 'package:cal_counting/newusequestionscreen/calculate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Bodyfat extends StatefulWidget {
  final String email;
  final String gender;
  final double weight;
  final double height;
  final String selectedday;
  final int age;

  const Bodyfat({
    super.key,
    required this.email,
    required this.gender,
    required this.weight,
    required this.height,
    required this.selectedday,
    required this.age,
  });

  @override
  State<Bodyfat> createState() => _BodyfatState();
}

class _BodyfatState extends State<Bodyfat> {
  final formkey = GlobalKey<FormState>();
  double Selectbodyfat = 0;

  final List<String> imagePath = [
    "assets/images/Untitled-1_02.jpg",
    "assets/images/Untitled-1_03.jpg",
    "assets/images/Untitled-1_04.jpg",
    "assets/images/Untitled-1_05.jpg",
    "assets/images/Untitled-1_06.jpg",
    "assets/images/Untitled-1_07.jpg",
    "assets/images/Untitled-1_08.jpg",
    "assets/images/Untitled-1_09.jpg",
    "assets/images/Untitled-1_10.jpg",
  ];

  final List<double> bodyfatvalue = [
    0.04,
    0.07,
    0.1,
    0.15,
    0.2,
    0.25,
    0.3,
    0.35,
    0.4
  ];

  void saveBodyfat(double bodyfat) {
    setState(() {
      Selectbodyfat = bodyfat;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => CalculateScreen(
            email: widget.email,
            gender: widget.gender,
            weight: widget.weight,
            height: widget.height,
            selectedday: widget.selectedday,
            age: widget.age,
            bodyfat: Selectbodyfat,
          ),
        ),
      );
    });
  }

  final TextEditingController BodyfatController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF000000), Color(0xFF010039)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "ปริมาณไขมันในร่างกาย",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              Form(
                key: formkey,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      child: TextFormField(
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        keyboardType: TextInputType.numberWithOptions(),
                        controller: BodyfatController,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                            hintText: "กรอก % ไขมันของท่าน",
                            hintStyle: TextStyle(
                                color:
                                    const Color.fromARGB(255, 145, 145, 145)),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15))),
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    FloatingActionButton(
                      onPressed: () {
                        double bodyfat = double.parse(BodyfatController.text);
                        double result = bodyfat / 100;

                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => CalculateScreen(
                                      email: widget.email,
                                      gender: widget.gender,
                                      weight: widget.weight,
                                      height: widget.height,
                                      selectedday: widget.selectedday,
                                      age: widget.age,
                                      bodyfat: result,
                                    )));
                      },
                      child: Text("ยืนยัน"),
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Text(
                "หรือ",
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(
                height: 10,
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.8,
                ),
                itemCount: imagePath.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      saveBodyfat(bodyfatvalue[index]);
                    },
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 8,
                      color: Colors.white,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            //ครอบด้วย Expand เพื่อให้รูปขยายเต็ม card
                            Expanded(
                              child: Image.asset(
                                imagePath[index],
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            //ค้อมเม้นเก็บไว้เผื่อใช้
                            // SizedBox(height: 1),
                            // Padding(
                            //   padding:
                            //       const EdgeInsets.symmetric(vertical: 8.0),
                            //   child: Text(
                            //     '${(bodyfatvalue[index] * 100).toInt()}%',
                            //     style: TextStyle(
                            //       fontSize: 16,
                            //       fontWeight: FontWeight.bold,
                            //       color: Colors.black,
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
