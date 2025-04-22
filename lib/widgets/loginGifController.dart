import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gif/gif.dart';

class LogoGifS extends StatefulWidget {
  const LogoGifS({super.key});

  @override
  State<LogoGifS> createState() => _LogoGifSState();
}

class _LogoGifSState extends State<LogoGifS> with TickerProviderStateMixin {
  late final GifController gif_controller;

  late bool gifCompleted;
  @override
  void initState() {
    // TODO: implement initState
    gif_controller = GifController(vsync: this);
    gifCompleted = false;
    super.initState();
  }

  @override
  void dispose() {
    gif_controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return
        // !gifCompleted
        //         ?
        Gif(
      image: AssetImage('assets/logo/hovee_rent_ V2.gif'),
      height: 60,
      width: 150,

      controller:
          gif_controller, // if duration and fps is null, original gif fps will be used.
      //fps: 20,
      duration: const Duration(seconds: 3),
      autostart: Autostart.no,
      placeholder: (context) => SvgPicture.asset(
        'assets/logo/hovee_rent_Logo.svg',
        width: 130,
        height: 40,
      ),
      // placeholder: (context) => Image(
      //   image: AssetImage('assets/logo/hovee.png'),
      //   //height: 40,
      //   width: 130,
      // ),

      onFetchCompleted: () {
        gif_controller.reset();
        gif_controller.forward();

        Future.delayed(Duration(seconds: 4), () {
          // print("\n\n\nqqqqqqqqqq\n\n\n");
          gifCompleted = true;
          setState(() {
            gif_controller.repeat();
          });
        });

        //gif_controller.stop();
      },
    );
    // : Image(
    //     image: AssetImage('assets/logo/hovee.png'),
    //     //height: 40,
    //     width: 130,
    //   );
  }
}
