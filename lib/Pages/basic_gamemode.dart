
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;


import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:camera/camera.dart'; //camerahoz kell

import 'package:rock_paper_scissor/Pages/advanced_gamemode.dart';
import 'package:rock_paper_scissor/Pages/basic_gamemode.dart';
import 'package:rock_paper_scissor/Pages/hand_signs.dart';

import 'package:stroke_text/stroke_text.dart'; //for stroke
import 'dart:ui';

//ezt majd ki kell torlni mert nem hasznalom
roundedBasicPlayButton(
  String displayText,
  Color colorButton,
  Color colorText,
  double borderRadius,
  Color borderColor,
  double fontSize,
  actionOnPressed,
  String imagePath,
) {
  return Center(
    child: MaterialButton(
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
  )
  );
}




class BasicMode extends StatefulWidget {
  const BasicMode({super.key});

  @override
  State<BasicMode> createState() => BasicModePlayAct();
}




class BasicModePlayAct extends State<BasicMode> {
  final GlobalKey<_CameraCaptureState> cameraKey = GlobalKey<_CameraCaptureState>();
  
  int _imgIndex=0;
  late Timer _imgSwitchTimer=Timer(Duration(seconds: 2), (){}); //képek változtatása
  Timer? _timerForPhoto; // 5 másodperces időzítő a kép késziítéséhez
  int _countdown = 5; // visszaszámlálás hossza
  bool cameraIsOn=false;
  bool gameStarted = false;
  



  File? selected_Image;
  String message = "Thinking...."; //kepre visszakapott uzenet
  String handSign = "None"; //kezjel neve amit felimsert
   
    
ulpodImage() async {
    //String server = "http://192.168.1.137:4000/photo"; // helyi szerver
    String server = "http://138.68.77.184:4000/photo"; //eredeti server

    final request = http.MultipartRequest("POST", Uri.parse(server));
    final headrer = {"Content-type": "multipart/form-data"};
    request.files.add(
      http.MultipartFile(
        'image',
        selected_Image!.readAsBytes().asStream(),
        selected_Image!.lengthSync(),
        filename: selected_Image!.path.split("/").last,
      ),
    );

    try {
      final response = await request.send();
      log("Status code: ${response.statusCode}");
      if (response.statusCode != 200) {
        log("Failed to upload image. Reason: ${response.reasonPhrase}");
        return;
      }
      http.Response res = await http.Response.fromStream(response);
      log("Szerver üzenet: ${res.body}");
      final resJson = jsonDecode(res.body);
      message = resJson['message'];
      handSign = resJson['hand_sign'];
      // Clear the image from screen after processing
      selected_Image = null;
      setState(() {});
    } catch (e) {
      log("Hiba történt feltöltés közbe vagy nem jött válasz a szervertől: $e");
      return;
    }
  }

   


  Future getImage() async {
    final pickedImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    selected_Image = File(pickedImage!.path);
    setState(() {});
  }

  void sendImgToServer () async{
       if (selected_Image != null) {
    await ulpodImage();
    
  }
  }



  final List<String> images = [
    'Assets/hands_single/Dislike.png',
    'Assets/hands_single/Fist.png',
    'Assets/hands_single/Like.png',
    'Assets/hands_single/oke.png',
    'Assets/hands_single/palm.png',
    'Assets/hands_single/points up.png',
    'Assets/hands_single/rock.png',
    'Assets/hands_single/two.png',
  ];


  
  // Időzitő a képek váltogatására minden 10 másodpercben
  @override
  void initState() {
    super.initState();
    _imgSwitchTimer = Timer.periodic(Duration(seconds: 10), (timer) {
      if (!mounted)
        return; // Ellenőrizzük, hogy a widget még használatban van-e
      setState(() {
        _imgIndex = (_imgIndex + 1) % 3;
      });
    });
  }

  // Megkezdjük a visszaszámlálást, amikor meghívásra kerül
  void _startCountdown() {
    _timerForPhoto?.cancel();
    _countdown = 2;

    _timerForPhoto = Timer.periodic(Duration(seconds: 1), (timer) {
       if(!mounted) return; // Ellenőrizzük, hogy a widget még használatban van-e
      
      if (_countdown >= 0) {
        //mikor eléri a 0-t akkor el fog tünni a szöveg ezért kell -1-ig menni
        if (_countdown == 1){
          cameraKey.currentState?.takePicture();
        }
        setState(() {
          _countdown--;
        });
      } else {
        timer.cancel();
         // Kép készítése a kamera segítségével
      }
    });
  }


  @override
  void dispose() {
    _imgSwitchTimer.cancel(); 
    super.dispose();
  }
StrokeText aranyFeketeSzel(double fontSize, String text) {
    return StrokeText(
      textAlign: TextAlign.center,
      text: text,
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
                colors: <Color>[Colors.yellow, Colors.yellow],
              ).createShader(const Rect.fromLTWH(90, 0, 100, 100)),

        fontSize: fontSize,
      ),
      strokeColor: Colors.black,
      strokeWidth: 7,
    );
  }
Container cameraIsTurnedOff() {
    return Container(
      width: MediaQuery.of(context).size.width * 1,
      height: MediaQuery.of(context).size.height * 0.40,

      padding: EdgeInsets.fromLTRB(30, 120, 30, 120),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
        onPressed: () async {
          setState(() {
            cameraIsOn = true;
          });
        },
        child: Ink(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('Assets/photos/Buton_basic_design_test1.png'),
              fit: BoxFit.fill,
            ),
            borderRadius: BorderRadius.circular(60),
          ),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            alignment: Alignment.center,
            child: Center(
              child: aranyFeketeSzel(25, "Start the camera")
            ),
          ),
        ),
      ),
    );
  
}
Stack cameraIsTurnedOn() {
    return Stack(
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 1,
          height: MediaQuery.of(context).size.height * 0.40,
          child:
              CameraCapture(), //meghivjuk a cameraCapture() függvényt ami segitsegevel bekapcosljuk a kamerat
        ),
        Positioned(
          child: Center(
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: Colors.black.withOpacity(0.3),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {},
              child: Text(
                "Adjust the camera so that your hand is clearly visible!",
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 7,
          right: 0,
          left: 0,
          child: Center(
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              onPressed: () async {
                setState(() {
                  gameStarted = true;
                  _startCountdown(); // elindítjuk a visszaszámlálást a játék kezdetéhez
                });
              },
              child: Text("Press when you're ready!"),
            ),
          ),
        ),
      ],
    );
  }

Stack gameStart(){
  return Stack(
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 1,
          height: MediaQuery.of(context).size.height * 0.40,
          child: Stack(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                child: CameraCapture(
                  key: cameraKey,
                  onPictureTaken: (XFile image) async {
                    // Fix orientation using image package
                    File file = File(image.path);
                    final bytes = await file.readAsBytes();
                    // Import 'package:image/image.dart' as img at the top of the file
                    img.Image? original = img.decodeImage(bytes);
                    if (original != null) {
                      img.Image fixed = img.bakeOrientation(original);
                      final fixedBytes = img.encodeJpg(fixed);
                      final tempPath = '${file.parent.path}/fixed_${file.uri.pathSegments.last}';
                      final fixedFile = await File(tempPath).writeAsBytes(fixedBytes);
                      // Don't show image on screen, just set it for server upload
                      selected_Image = fixedFile;
                      sendImgToServer();
                    } else {
                      // Don't show image on screen, just set it for server upload
                      selected_Image = file;
                      sendImgToServer();
                    }
                  },
                ),
              ),

              Center(
                child: aranyFeketeSzel(90, _countdown>=0?'$_countdown': "")
              ),
              Center(
                child: aranyFeketeSzel(20, _countdown>=0?"":handSign!="None"?"Hand Sign: $handSign":"Processing the image...")
              ),
              
            ],
          ), //meghivjuk a cameraCapture() függvényt ami segitsegevel bekapcosljuk a kamerat
        ),

       
        Positioned(
          child: Center(
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: Colors.black.withOpacity(0.3),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {},
              child: Text(
                "When the countdown reaches 0, show a hand signal to the camera.",
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
       
       

        
        
      ],
    );
}
@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Basic mode"), backgroundColor: Colors.yellow),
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
         filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4), 
         child: Container(
           color: Colors.black.withOpacity(0), 
          ),
         ),
        ),
      
       Stack(
    children: [
       Column( 
       children: [
          Row(
            children: [
              Expanded(
                flex: 1,
                child: !cameraIsOn?cameraIsTurnedOff():(!gameStarted? cameraIsTurnedOn() :gameStart()) //ha be van kapcsolva a kamera akkor a cameraIsTurnedOn() függvényt hívja meg, ha nincs akkor a cameraIsTurnedOff() függvényt így sokkal átláthatóbb lesz a kód ha külön fv hívjuk meg
                ),
            ],
          ),
       Row(
        children: [
           Expanded(
      child: AnimatedImageSwitcher(), // váltogassa a kezeket
    ),

        ],
       )

    ])
    ])
      
      
     ]) 
    );
  }
}

//camera 

class CameraCapture extends StatefulWidget {

  final void Function(XFile)? onPictureTaken;
  const CameraCapture({Key? key, this.onPictureTaken}) : super(key: key);

  @override
  _CameraCaptureState createState() => _CameraCaptureState();
}

class _CameraCaptureState extends State<CameraCapture> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  //fényképet fog késziteni
  Future<void> takePicture() async {
    try {
      await _initializeControllerFuture; // biztosítjuk, hogy a kamera inicializálva legyen

      final image = await _controller!.takePicture();
      log('Picture taken: ${image.path}');
      if (widget.onPictureTaken != null) {
        widget.onPictureTaken!(image);
      }
    } catch (e) {
      log('Error taking picture: $e');
    }
  }

  //az első kamera bekapcsolása ha nem elérhető akkor a hátsót kapcsolja be
  Future<void> initCamera() async {
    try {
      final cameras = await availableCameras();
      final firstCamera = cameras.first; //elso kamera
      final fronCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      ); 

      

      _controller = CameraController(
        fronCamera,
        ResolutionPreset.medium,
      );

      _initializeControllerFuture = _controller!.initialize();
      setState(() {}); 
    } catch (e) {
     log('Error initializing camera: \n $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || _initializeControllerFuture == null) {
      return Center(child: CircularProgressIndicator());
    }

    return FutureBuilder<void>(
      future: _initializeControllerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return AspectRatio(
            aspectRatio: _controller!.value.aspectRatio,
            child: CameraPreview(_controller!),
          );
        } else {
          return Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}

//camera


//kezek animációja és váltogatása

class AnimatedImageSwitcher extends StatefulWidget {
  const AnimatedImageSwitcher({super.key});

  @override
  State<AnimatedImageSwitcher> createState() => _AnimatedImageSwitcherState();
}

class _AnimatedImageSwitcherState extends State<AnimatedImageSwitcher> {
  final List<String> _images = [
    'Assets/hands_single/Dislike.png',
    'Assets/hands_single/Fist.png',
    'Assets/hands_single/Like.png',
    'Assets/hands_single/oke.png',
    'Assets/hands_single/palm.png',
    'Assets/hands_single/points up.png',
    'Assets/hands_single/rock.png',
    'Assets/hands_single/two.png',
  ];

  int _currentIndex = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(Duration(seconds: 10), (Timer t) {
      setState(() {
        _currentIndex = (_currentIndex + 1) % _images.length;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height * 0.40,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        switchInCurve: Curves.easeIn,
        switchOutCurve: Curves.easeOut,
        // animation duration
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: Opacity(
          opacity: 0.6,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 30, 0, 0),
            child: Image.asset(
              _images[_currentIndex],
              key: ValueKey<String>(_images[_currentIndex]), // Important!
              fit: BoxFit.contain,
            ),
        ),
      ),
    )
    );
  }
}





