import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gif/gif.dart';

class LogoGif extends StatefulWidget {
  const LogoGif({super.key});

  @override
  State<LogoGif> createState() => _LogoGifState();
}

class _LogoGifState extends State<LogoGif> with TickerProviderStateMixin {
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
      image: const AssetImage('assets/hovee Rent loader.gif'),
      height: 50,
      width: 150,

      controller:
          gif_controller, // if duration and fps is null, original gif fps will be used.
      //fps: 20,
      duration: const Duration(seconds: 3),
      autostart: Autostart.no,
      placeholder: (context) => SvgPicture.asset(
        'assets/hovee Rent complete logo.svg',
        //'assets/hovee Rent loader.svg',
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

        Future.delayed(const Duration(seconds: 3), () {
          // print("\n\n\nqqqqqqqqqq\n\n\n");
          gifCompleted = true;
          setState(() {
            gif_controller.stop();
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
