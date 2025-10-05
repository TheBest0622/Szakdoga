import 'dart:convert';
import 'dart:io';



import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http; //elérjük a servert
import 'package:camera/camera.dart'; //camerahoz kell

import 'package:rock_paper_scissor/Pages/advanced_gamemode.dart';
import 'package:rock_paper_scissor/Pages/basic_gamemode.dart';
import 'package:rock_paper_scissor/Pages/hand_signs.dart';

import 'package:stroke_text/stroke_text.dart'; //for stroke
import 'dart:ui'; // ImageFilter

void main() {
 //pluginok inicializalva legyenek 100% a camerahoz
 
  runApp(const MyApp());
  
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kő Pappir Ollo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(title: 'Flutter Demo Home Pag'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(""), backgroundColor: Colors.blue),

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
      
        buildBudy()
      
      
     ]) );
  }

  roundedButton(
    String displayText,
    Color colorButton,
    Color colorText,
    double borderRadius,
    Color borderColor,
    double fontSize,
    actionOnPressed,
  ) {
    return MaterialButton(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(color: borderColor),
      ),

      minWidth: double.infinity,
      color: colorButton,
      textColor: colorText,
      onPressed: actionOnPressed,
      child: Text(
        displayText,
        style: TextStyle(
          fontFamily: 'PalanquinDark',
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      ),
    );
  }



roundedButtonBasic(
  String displayText,
  Color colorButton,
  Color colorText,
  double borderRadius,
  Color borderColor,
  double fontSize,
  actionOnPressed,
  String imagePath,
) {
  return MaterialButton(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: BorderSide(color: borderColor),
    ),
    padding: EdgeInsets.zero,
 
    onPressed: actionOnPressed,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      
      child: Container(
        height: 100, // Set height explicitly
        width: double.infinity, // Full width
        
        decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('Assets/photos/Buton_basic_design_test1.png'),
                    fit: BoxFit.cover,
                  
              ),
        ),
        
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imagePath,
               opacity: AlwaysStoppedAnimation(0),
              fit: BoxFit.fill,
             
            ),
            
            Center(
                child: StrokeText(
                  textAlign: TextAlign.center,
                  text: displayText,
                  textStyle: TextStyle(
                    shadows: [
                      Shadow(
                        color: Colors.yellow,
                        offset: Offset(1, 2),
                        blurRadius: 25,
                      ),
                    ],
                    fontFamily: 'Cherry_Bomb_One',
                    foreground:
                        Paint()
                          ..shader = RadialGradient(
                            center: Alignment.center,
                            radius: 2,
                            colors: <Color>[
                              Colors.yellow,
                              Colors.yellow,
                            ],
                          ).createShader(const Rect.fromLTWH(90, 0, 100, 100)),

                    fontSize: fontSize,
                  ),
                  strokeColor: Colors.black,
                  strokeWidth: 7,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}


roundedButtonAdvancedMode(
  String displayText,
  Color colorButton,
  Color colorText,
  double borderRadius,
  Color borderColor,
  double fontSize,
  actionOnPressed,
  String imagePath,
) {
  return MaterialButton(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: BorderSide(color: borderColor),
    ),
    padding: EdgeInsets.zero,
 
    onPressed: actionOnPressed,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      
      child: Container(
        height: 100, // Set height explicitly
        width: double.infinity, // Full width
        
        decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('Assets/photos/Button_design_advanced_test2.png'),
                    fit: BoxFit.cover,
                  
              ),
        ),
        
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imagePath,
               opacity: AlwaysStoppedAnimation(0),
              fit: BoxFit.fill,
             
            ),
            
            Center(
                child: StrokeText(
                  textAlign:TextAlign.center,
                  text: displayText,
                  textStyle: TextStyle(
                    shadows: [Shadow(
                      color:Colors.grey,
                      offset: Offset(2,3),
                      blurRadius: 10
                    ),],
                    fontFamily: 'Cherry_Bomb_One',
                    foreground:
                        Paint()
                          ..shader = RadialGradient(
                            center: Alignment.center,
                            radius: 2,
                            colors: <Color>[Colors.lightBlue, Colors.blueAccent,]
                          ).createShader(const Rect.fromLTWH(90, 0, 100, 100)),

                    fontSize: fontSize,
                    
                  ),
                  strokeColor: Colors.white ,
                  strokeWidth: 7,
                
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

  Widget buildBudy() {
    return  Column(
        //mainAxisAlignment: MainAxisAlignment.center
        children: [
          //Hand SIgns
          //selected_Image==null ? Text("select an image") : Image.file(selected_Image!),

          //Image.asset('Assets/photos/Parrot.gif',width:40,height:40,fit:BoxFit.contain),
          Padding(
            padding:EdgeInsets.fromLTRB(0, 10, 150, 10),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.40,
              height: 40,
              
              child: roundedButton(
                "Tutorial",
                Colors.red, //button color
                Colors.black, //text color
                40, //border radius
                Colors.black, //border color
                17, //font size
                () {
                  //points too
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HandSigns(),
                    ), //ide Basic gamemodhoz gamemodhoz
                  );
                },
                
              ),
            ),
          ),
           Text(
            "THE",
            style: TextStyle(
              color: Colors.black,
              fontFamily: 'Cherry_Bomb_One',
              fontSize: 70,
              height: 1.2
              
            ),
          ),
          Text(
            "ULTIMATE",
            style: TextStyle(
              
              fontFamily: 'Cherry_Bomb_One',
              //fontWeight: FontWeight.bold,
              foreground: Paint() ..shader =RadialGradient(
                center:Alignment.center,
                radius: 2,
                colors:<Color>[
                  
                  Colors.lightBlueAccent,
                  Colors.lightBlue,
                ],
                
              ).createShader(
                  const Rect.fromLTWH(50, 0, 200,150),
              ),
              fontSize: 42,
              height: 0.3,
              
            ),
          ),
          SizedBox(height: 25,),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('Assets/photos/Rock.png',width: 35,height: 35,fit: BoxFit.contain,),
              Image.asset('Assets/photos/Paper.png',width: 35,height: 35,fit: BoxFit.contain,),
              Image.asset('Assets/photos/Ollo.png',width: 35,height: 35,fit: BoxFit.contain,),
              //Image.asset('Assets/photos/Parrot.gif',width:40,height:40,fit:BoxFit.contain),
            ],
          )  
          ,
          //Basic gamemod
          SizedBox(height: 25),
          StrokeText(
                  textAlign:TextAlign.center,
                  text: 'Gamemodes',
                  textStyle: TextStyle(
                    shadows: [Shadow(
                      color:Colors.grey,
                      offset: Offset(2,3),
                      blurRadius: 10
                    ),],
                    fontFamily: 'Cherry_Bomb_One',
                    foreground:
                        Paint()
                          ..shader = RadialGradient(
                            center: Alignment.center,
                            radius: 2,
                            colors: <Color>[Colors.black, Colors.grey,]
                          ).createShader(const Rect.fromLTWH(90, 0, 100, 100)),

                    fontSize: 30,
                    
                  ),
                  strokeColor: Colors.white ,
                  strokeWidth: 7,
                
                ),
        
          SizedBox(height: 25,),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.80,
            height: MediaQuery.of(context).size.height * 0.10,
            
            child: roundedButtonBasic(
              "Basic",
              Colors.yellow,//button color
              Colors.black, //text color
              40, //border radius
              Colors.black,//border color
              50,//font size
              () {//points too
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BasicMode(),
                  ), //ide Basic gamemodhoz gamemodhoz
                );
              },
              'Assets/photos/Buton_basic_design_test1.png'
            ),
          ), //Advanced gamemod
          SizedBox(height: 50),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.85,
            height: MediaQuery.of(context).size.height * 0.1,
           
            child: roundedButtonAdvancedMode(
              "Advanced",
              Colors.lightBlue,//button color
              Colors.black, //text color
              40, //border radius
              Colors.black,//border color
              45,//font size
              () {//points too
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdvancedGamemode(),
                  ), //ide Advanced gamemodhoz
                );
              },
             'Assets/photos/fire.gif' 
            ),
          ),
        ],
      
    );
  }
}

