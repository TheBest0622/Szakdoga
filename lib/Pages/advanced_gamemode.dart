import 'package:flutter/material.dart';
import 'dart:ui';

advancedGamemodeBody() {
  return Container();
}

class AdvancedGamemode extends StatefulWidget {
  const AdvancedGamemode({super.key});

  @override
  State<AdvancedGamemode> createState() => AdvancedGamemodeState();
}

class AdvancedGamemodeState extends State<AdvancedGamemode> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Advanced gamemode"),
        backgroundColor: Colors.blue,
      ),
      body: Stack(
      // Background with gradient + image
      children: [ 
        Opacity(
          opacity: 0.7,
        child:  Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepOrangeAccent.withOpacity(0),
              Colors.white.withBlue(100),
            ],
          ),
          image: DecorationImage(
           image: AssetImage('Assets/photos/body_deesgin_test2.png'),
           fit: BoxFit.cover,
           
          ),
        ),
      ),
        ),
        // Blur layer
        Positioned.fill(
         child: BackdropFilter(
         filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4), // Adjust blur strength here
         child: Container(
           color: Colors.black.withOpacity(0), // Transparent layer required for blur to apply
          ),
         ),
        ),
      
       advancedGamemodeBody(),
      
      
     ]) 
    );
  }
}
