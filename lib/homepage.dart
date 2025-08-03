import 'package:flappybird/bird.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'barriers.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  static double birdYaxis = 0;
  int score = 0;
  int best = 0;
  double time = 0;
  double height = 0;
  double initialHeight = birdYaxis;
  bool gameHasStarted = false;
  static double barrierXone = 1;
  double barrierXtwo = barrierXone + 1.5;
  void jump() {
    setState(() {});
    time = 0;
    initialHeight = birdYaxis;
  }

  bool birdIsDead() {
    // Bird size
    const double birdWidth = 0.1;
    const double birdHeight = 0.1;

    // Barrier sizes (use your barrier sizes)
    const double barrierWidth = 0.2;

    // Check first barrier (bottom & top)
    if (barrierXone < birdWidth && barrierXone > -barrierWidth) {
      // Top barrier height
      if (birdYaxis < -0.5 || birdYaxis > 0.5) {
        return true;
      }
    }

    // Check second barrier
    if (barrierXtwo < birdWidth && barrierXtwo > -barrierWidth) {
      if (birdYaxis < -0.7 || birdYaxis > 0.4) {
        return true;
      }
    }

    return false;
  }

  void startGame() {
    gameHasStarted = true;
    Timer.periodic(Duration(milliseconds: 60), (timer) {
      time += 0.05;
      height =
          -4.9 * time * time + 2.8 * time; //this is the formula for the jump

      setState(() {
        birdYaxis = initialHeight - height; //this will make the bird jump
      });
      setState(() {
        if (barrierXone < -1.6) {
          barrierXone += 3;
        } else {
          barrierXone -= 0.05;
        }
        if (barrierXtwo < -1.6) {
          barrierXtwo += 3;
        } else {
          barrierXtwo -= 0.05;
        }
        // Increase score when bird passes barriers (approx bird X position is 0)
        if (barrierXone < 0.0 && barrierXone > -0.05) {
          score++;
        }
        if (barrierXtwo < 0.0 && barrierXtwo > -0.05) {
          score++;
        }
      });
      if (birdYaxis > 1) {
        timer.cancel(); //this will stop the jump when the bird reaches the top
        gameHasStarted = false;
      }
      // Game over if bird hits the ground or collides with a barrier
      if (birdYaxis > 1 || birdIsDead()) {
        timer.cancel();
        gameHasStarted = false;
        _showGameOverDialog();
      }
    });
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      //Sets the color of the background behind the dialog
      barrierColor: Colors.black.withOpacity(
        0.4,
      ), // background overlay (optional)
      //builder is fct how return the widget
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.transparent, // fully transparent background
          elevation: 0, // removes shadow
          contentPadding: EdgeInsets.zero, // remove default padding
          //Replaces the default dialog content with a custom Container — this lets us style it however we want (rounded corners, border, etc.).
          content: Container(
            decoration: BoxDecoration(
              color: const Color.fromARGB(
                255,
                105,
                233,
                101,
              ).withOpacity(0.9), // semi-transparent inner box
              borderRadius: BorderRadius.circular(20), // rounded corners
              border: Border.all(
                color: Colors.redAccent, // border color
                width: 3, // border thickness
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Game Over",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text("Tap to restart", style: TextStyle(fontSize: 18)),
                SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    //Closes the dialog
                    Navigator.of(context).pop();
                    resetGame();
                  },
                  child: Text("Restart"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void resetGame() {
    setState(() {
      birdYaxis = 0;
      barrierXone = 1;
      barrierXtwo = barrierXone + 1.5;
      time = 0;
      initialHeight = 0;
      gameHasStarted = false;

      if (score > best) {
        best = score;
      }
      score = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (gameHasStarted) {
          jump();
        } else {
          startGame();
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              flex: 2,
              child: Stack(
                // the stack is for barriers
                children: [
                  AnimatedContainer(
                    alignment: Alignment(
                      0,
                      birdYaxis,
                    ), //to define the position of the bird  1 for the hozontal axis the ohter for vertical axis

                    duration: Duration(milliseconds: 0),
                    color: Colors.blue,
                    child: Mybird(),
                  ),
                  Container(
                    alignment: Alignment(0, -0.3),
                    child: gameHasStarted
                        ? Text("")
                        : Text(
                            'T A P  T O  P L A Y ',
                            style: TextStyle(fontSize: 20, color: Colors.white),
                          ),
                  ),
                  AnimatedContainer(
                    alignment: Alignment(barrierXone, 1.1),
                    duration: Duration(milliseconds: 0),
                    child: MyBarrier(size: 200.0),
                  ),
                  AnimatedContainer(
                    alignment: Alignment(barrierXone, -1.1),
                    duration: Duration(milliseconds: 0),
                    child: MyBarrier(size: 200.0),
                  ),
                  AnimatedContainer(
                    alignment: Alignment(barrierXtwo, 1.1),
                    duration: Duration(milliseconds: 0),
                    child: MyBarrier(size: 150.0),
                  ),
                  AnimatedContainer(
                    alignment: Alignment(barrierXtwo, -1.1),
                    duration: Duration(milliseconds: 0),
                    child: MyBarrier(size: 250.0),
                  ),
                ],
              ),
            ),
            Container(height: 15, color: Colors.lightGreen),
            Expanded(
              child: Container(
                color: Colors.brown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Score ',
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                        Text(
                          score.toString(),
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Best ',
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                        Text(
                          best.toString(),
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
