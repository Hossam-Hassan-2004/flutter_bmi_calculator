import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:async'; // Required for continuous increment/decrement

void main() => runApp(BMICalculator());

enum Gender { male, female }

class BMICalculator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF0A0E21),
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0A0E21)),
      ),
      home: InputPage(),
    );
  }
}

class InputPage extends StatefulWidget {
  @override
  _InputPageState createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  Gender? selectedGender;
  int height = 180;
  int weight = 70;
  int age = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BMI CALCULATOR')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // GENDER SECTION
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: GenderCard(
                    color: selectedGender == Gender.male ? Colors.green : const Color(0xFF1D1E33),
                    icon: FontAwesomeIcons.mars,
                    label: 'MALE',
                    onPress: () => setState(() => selectedGender = Gender.male),
                  ),
                ),
                Expanded(
                  child: GenderCard(
                    color: selectedGender == Gender.female ? Colors.green : const Color(0xFF1D1E33),
                    icon: FontAwesomeIcons.venus,
                    label: 'FEMALE',
                    onPress: () => setState(() => selectedGender = Gender.female),
                  ),
                ),
              ],
            ),
          ),

          // HEIGHT SLIDER SECTION
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF1D1E33),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('HEIGHT', style: TextStyle(fontSize: 18, color: Colors.white70)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('$height', style: const TextStyle(fontSize: 50, fontWeight: FontWeight.w900)),
                      const Text('cm', style: TextStyle(fontSize: 18, color: Colors.white70)),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      thumbColor: const Color(0xFFEB1555),
                      activeTrackColor: Colors.white,
                      inactiveTrackColor: const Color(0xFF8D8E98),
                      overlayColor: const Color(0x29EB1555),
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 15.0),
                      valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
                      valueIndicatorColor: const Color(0xFFEB1555),
                      showValueIndicator: ShowValueIndicator.always,
                    ),
                    child: Slider(
                      value: height.toDouble(),
                      min: 120,
                      max: 220,
                      label: height.toString(),
                      onChanged: (double newValue) {
                        setState(() => height = newValue.round());
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // WEIGHT & AGE SECTION (With Continuous Press Logic)
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: ControlCard(
                    label: 'WEIGHT',
                    value: weight,
                    onIncrement: () => setState(() => weight++),
                    onDecrement: () => setState(() { if (weight > 0) weight--; }),
                  ),
                ),
                Expanded(
                  child: ControlCard(
                    label: 'AGE',
                    value: age,
                    onIncrement: () => setState(() => age++),
                    onDecrement: () => setState(() { if (age > 0) age--; }),
                  ),
                ),
              ],
            ),
          ),

          // CALCULATE BUTTON
          GestureDetector(
            onTap: () {
              double bmi = weight / ((height / 100) * (height / 100));
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ResultPage(bmiResult: bmi.toStringAsFixed(1)),
                ),
              );
            },
            child: Container(
              color: const Color(0xFFEB1555),
              margin: const EdgeInsets.only(top: 10),
              width: double.infinity,
              height: 80,
              child: const Center(
                child: Text('CALCULATE', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- CONTINUOUS PRESS HELPER WIDGET ---

class ControlCard extends StatefulWidget {
  final String label;
  final int value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  ControlCard({required this.label, required this.value, required this.onIncrement, required this.onDecrement});

  @override
  _ControlCardState createState() => _ControlCardState();
}

class _ControlCardState extends State<ControlCard> {
  Timer? _timer;

  void _startTimer(VoidCallback action) {
    action(); // Run once immediately on tap
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      action(); // Continue running every 100ms
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: const Color(0xFF1D1E33), borderRadius: BorderRadius.circular(10)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(widget.label, style: const TextStyle(fontSize: 18, color: Colors.white70)),
          Text('${widget.value}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // DECREMENT BUTTON
              GestureDetector(
                onTapDown: (_) => _startTimer(widget.onDecrement),
                onTapUp: (_) => _stopTimer(),
                onTapCancel: () => _stopTimer(),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(color: Color(0xFF4C4F5E), shape: BoxShape.circle),
                  child: const Icon(Icons.remove, color: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
              // INCREMENT BUTTON
              GestureDetector(
                onTapDown: (_) => _startTimer(widget.onIncrement),
                onTapUp: (_) => _stopTimer(),
                onTapCancel: () => _stopTimer(),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(color: Color(0xFF4C4F5E), shape: BoxShape.circle),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- GENDER CARD WIDGET ---

class GenderCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onPress;

  GenderCard({required this.color, required this.icon, required this.label, required this.onPress});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPress,
      child: Container(
        margin: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80),
            const SizedBox(height: 15),
            Text(label, style: const TextStyle(fontSize: 18, color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

// --- RESULT PAGE ---

class ResultPage extends StatelessWidget {
  final String bmiResult;
  ResultPage({required this.bmiResult});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Result')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: const Color(0xFF1D1E33), borderRadius: BorderRadius.circular(10)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    double.parse(bmiResult) > 25 ? "OVERWEIGHT" : "NORMAL",
                    style: const TextStyle(color: Colors.red, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 50),
                  Text(bmiResult, style: const TextStyle(fontSize: 100, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEB1555),
              minimumSize: const Size(double.infinity, 80),
            ),
            child: const Text('RE-CALCULATE', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }
}