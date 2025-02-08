import 'package:cal_counting/newusequestionscreen/calculate.dart';
import 'package:flutter/material.dart';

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
  double selectedBodyfat = 0;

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

  final List<double> bodyfatValue = [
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
      selectedBodyfat = bodyfat;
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
            bodyfat: selectedBodyfat,
          ),
        ),
      );
    });
  }

  final TextEditingController bodyfatController = TextEditingController();
  double _scaleFactor = 1.0; // New variable for scale effect

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/bodyfatBG.gif"),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  "ปริมาณไขมันในร่างกาย",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Form(
                  key: formkey,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: bodyfatController,
                          decoration: InputDecoration(
                            hintText: "กรอกปริมาณไขมัน (%)",
                            hintStyle: const TextStyle(color: Colors.grey),
                            filled: true,
                            fillColor: Colors.grey[200],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          if (bodyfatController.text.isNotEmpty) {
                            saveBodyfat(
                                double.parse(bodyfatController.text) / 100);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text("บันทึก"),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  "หรือเลือกจากตัวเลือกด้านล่าง",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: imagePath.length,
                    itemBuilder: (context, index) {
                      return MouseRegion(
                        onEnter: (_) {
                          setState(() {
                            _scaleFactor = 1.1; // Increase size on hover
                          });
                        },
                        onExit: (_) {
                          setState(() {
                            _scaleFactor = 1.0; // Reset size
                          });
                        },
                        child: GestureDetector(
                          onTap: () {
                            saveBodyfat(bodyfatValue[index]);
                          },
                          child: Card(
                            color: selectedBodyfat == bodyfatValue[index]
                                ? Colors.blue.withOpacity(0.2)
                                : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 6,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Transform.scale(
                                scale: _scaleFactor, // Apply the scale factor
                                child: Image.asset(
                                  imagePath[index],
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
