import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'package:who_we/constants/colorconstants.dart';

class CustomAppBarHeader extends StatefulWidget implements PreferredSizeWidget {
  // final bool? isTenantHome;
  // final bool? isOwnerHome;
  final bool? isBottomMenu;
  final bool? showQR;
  final VoidCallback? onTapQR;
  final int? usertype;
  final VoidCallback? onTapScanner;
  final bool? showScanner;
  final VoidCallback? onDashBoardBack;
  final VoidCallback? onClearFilter;
  final bool? showDownload;
  final VoidCallback? onDownload;
  final bool? showLocation;
  final VoidCallback? onLocation;
  final bool? showFavourite;
  final VoidCallback? onFavourite;
  final Widget? actions;

  const CustomAppBarHeader(
      {Key? key,
      this.showQR,
      this.onTapQR,
      this.usertype,
      this.onTapScanner,
      this.showScanner,
      // this.isOwnerHome,
      // this.isTenantHome,
      this.isBottomMenu,
      this.onDashBoardBack,
      this.onClearFilter,
      this.onDownload,
      this.showDownload,
      this.showLocation,
      this.onLocation,
      this.showFavourite,
      this.actions,
      this.onFavourite})
      : super(key: key);

  @override
  State<CustomAppBarHeader> createState() => _CustomAppBarHeaderState();

  // @override
  // Size get preferredSize => throw UnimplementedError();
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarHeaderState extends State<CustomAppBarHeader> {
  // late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            offset: Offset(-2, 4),
            blurRadius: 3,
            spreadRadius: 0,
          ),
        ],
      ),
      child: AppBar(
        surfaceTintColor: Colors.white,
        leading: widget.isBottomMenu != null && widget.isBottomMenu!
            ? IconButton(
                onPressed: () {
                  if (widget.onDashBoardBack != null) widget.onDashBoardBack!();
                },
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: AppColors.app_primary_color,
                ),
              )
            : IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: AppColors.app_primary_color,
                ),
              ),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Image.asset(
          'assets/chennai_pg.png',
          width: 60,
          height: 60,
        ),
        // SvgPicture.asset(
        //   height: 35,
        //   'assets/appBar_log.svg',
        // ),
        //LogoGif(),
        actions: [
          if (widget.actions != null) widget.actions!,
          if (widget.showQR != null && widget.showQR!)
            IconButton(
                onPressed: () {
                  widget.onTapQR!();
                },
                icon: const Icon(Icons.qr_code))
          else if (widget.usertype != null &&
              //widget.usertype == 1 &&
              !widget.showQR! &&
              widget.showScanner != null &&
              widget.showScanner!)
            IconButton(
                onPressed: () {
                  // widget.onTapQR!();
                  widget.onTapScanner!();
                },
                icon: const Icon(
                  Icons.qr_code_scanner_outlined,
                  color: AppColors.secondary_color,
                )),
          if (widget.onClearFilter != null)
            IconButton(
                onPressed: () => widget.onClearFilter!(),
                icon: const Icon(
                  Icons.refresh_outlined,
                  color: AppColors.secondary_color,
                )),
          if (widget.showDownload != null && widget.showDownload!)
            IconButton(
                onPressed: () => widget.onDownload!(),
                icon: const Icon(
                  Icons.download_outlined,
                  color: AppColors.secondary_color,
                )),
          if (widget.showLocation != null && widget.showLocation!)
            IconButton(
                onPressed: () => widget.onLocation!(),
                icon: const Icon(
                  Icons.refresh_outlined,
                  color: AppColors.secondary_color,
                )),
          if (widget.showFavourite != null && widget.showFavourite!)
            IconButton(
                onPressed: () => widget.onFavourite!(),
                icon: const Icon(
                  Icons.favorite,
                  color: AppColors.secondary_color,
                ))
        ],
      ),
    );
  }
}
