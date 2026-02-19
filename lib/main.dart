import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(MaterialApp(home: DigitalPetApp()));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 100;

  final TextEditingController _nameController = TextEditingController();

  Timer? _hungerTimer;
  Timer? _winTimer;

  int _happyDuration = 0;

  @override
  void initState() {
    super.initState();

    _hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      setState(() {
        hungerLevel += 5;
        if (hungerLevel > 100) {
          hungerLevel = 100;
        }
        _checkGameStatus();
      });
    });

    _winTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (happinessLevel > 80) {
        _happyDuration++;
        if (_happyDuration >= 180) {
          _showDialog("You Win!", "Your pet stayed happy for 3 minutes!");
        }
      } else {
        _happyDuration = 0;
      }
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    super.dispose();
  }

  void _playWithPet() {
    setState(() {
      happinessLevel += 10;
      _updateHunger();
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel -= 10;
      _updateHappiness();
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }
  }

  void _updateHunger() {
    setState(() {
      hungerLevel += 5;
      if (hungerLevel > 100) {
        hungerLevel = 100;
        happinessLevel -= 20;
      }
    });
  }

  String _getMood() {
    if (happinessLevel > 70) {
      return "Happy 😄";
    } else if (happinessLevel >= 30) {
      return "Okay 🙂";
    } else {
      return "Sad 😢";
    }
  }

  void _playAndCheck() {
    _playWithPet();

    setState(() {
      energyLevel -= 10;
      if (energyLevel < 0) {
        energyLevel = 0;
      }
    });

    _checkGameStatus();
  }

  void _feedAndCheck() {
    _feedPet();

    setState(() {
      energyLevel += 5;
      if (energyLevel > 100) {
        energyLevel = 100;
      }
    });

    _checkGameStatus();
  }

  void _checkGameStatus() {
    if (hungerLevel == 100 && happinessLevel <= 10) {
      _showDialog("Game Over", "Your pet is extremely unhappy!");
    }
  }

  void _showDialog(String title, String message) {
    _hungerTimer?.cancel();
    _winTimer?.cancel();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
              child: Text("Restart"),
            ),
          ],
        );
      },
    );
  }

  void _resetGame() {
    setState(() {
      happinessLevel = 50;
      hungerLevel = 50;
      energyLevel = 100;
      _happyDuration = 0;
    });

    _hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      setState(() {
        hungerLevel += 5;
        if (hungerLevel > 100) {
          hungerLevel = 100;
        }
        _checkGameStatus();
      });
    });

    _winTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (happinessLevel > 80) {
        _happyDuration++;
        if (_happyDuration >= 180) {
          _showDialog("You Win!", "Your pet stayed happy for 3 minutes!");
        }
      } else {
        _happyDuration = 0;
      }
    });
  }

  Color _moodColor(int happinessLevel) {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Digital Pet')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: TextField(
                controller: _nameController,
                decoration: InputDecoration(labelText: "Enter Pet Name"),
              ),
            ),
            SizedBox(height: 10.0),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  petName = _nameController.text;
                });
              },
              child: Text("Set Name"),
            ),
            SizedBox(height: 20.0),
            Text('Name: $petName', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 16.0),
            Text(
              'Happiness Level: $happinessLevel',
              style: TextStyle(fontSize: 20.0),
            ),
            SizedBox(height: 16.0),
            Text(
              'Hunger Level: $hungerLevel',
              style: TextStyle(fontSize: 20.0),
            ),
            SizedBox(height: 16.0),
            Text(
              'Energy Level: $energyLevel',
              style: TextStyle(fontSize: 20.0),
            ),
            SizedBox(height: 8.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: LinearProgressIndicator(
                value: energyLevel / 100,
                minHeight: 10,
              ),
            ),
            SizedBox(height: 8.0),
            Text('Mood: ${_getMood()}', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: _playAndCheck,
              child: Text('Play with Your Pet'),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _feedAndCheck,
              child: Text('Feed Your Pet'),
            ),
            SizedBox(height: 20.0),
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                _moodColor(happinessLevel),
                BlendMode.modulate,
              ),
              child: Image.asset('assets/pet_image.png', height: 150),
            ),
          ],
        ),
      ),
    );
  }
}
