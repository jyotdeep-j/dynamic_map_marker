
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../app_color.dart';



class AppButton extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final double? paddingTop;
  final double? paddingBottom;
  final double? margin;
  final double? borderRadius;
  final Color? shadowColor;
  final Color? buttonColor;
  final Color? borderColor;
  final double? blurRadius;
  final double? width;
  final double? height;
  final double? drawableMargin;
  final VoidCallback? onPressed;
  final Color? textColor;
  final dynamic drawableLeft;
  final dynamic textSize;
  final dynamic  appTextStyle;

  final bool ? isClicked;

  final bool? showShadow;

  const AppButton(
      {required this.text,
      this.style,
      this.paddingTop,
      this.paddingBottom,
      this.margin,
      this.width,
      this.height,
      this.drawableLeft,
      this.blurRadius,
      this.drawableMargin,
      this.shadowColor,
      this.textColor,
      this.buttonColor,
      this.isClicked=false,
      this.borderColor,
      this.onPressed,
      this.borderRadius,
        this.showShadow,
      this.textSize,
        this.appTextStyle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(

        decoration: BoxDecoration(

          color: buttonColor ?? AppColor.themeColor,
          shape: BoxShape.rectangle,
            boxShadow: showShadow ==true? [
                BoxShadow(
                color: Colors.grey.withOpacity(0.2), // Shadow color
                spreadRadius: 2, // How wide the shadow spreads
                blurRadius: 8, // How soft or sharp the shadow appears
                offset: Offset(0, 2), // Horizontal and vertical offset of shadow
              ),
            ]:[],
          border: Border.all(
              width: 1.0.w,
              color: (borderColor ?? buttonColor ?? AppColor.themeColor)),
          borderRadius: BorderRadius.all(
            Radius.circular(
              borderRadius ?? 16.r,
            ),
          ),
        ),
        width: width ?? MediaQuery.of(context).size.width,
        height: height ?? 55.h,
        margin: EdgeInsets.symmetric(horizontal: margin ?? 0),
        padding: const EdgeInsets.only(top: 5, bottom: 5, left: 0, right: 0),
        child: isClicked==true?
          Center(
            child: SpinKitCircle(
            color: Colors.white,   // Set the color for the spinner
            size: 45.r,            // Set the size of the spinner
                    ),
          )


            :Center(
          child: drawableLeft == null
              ? getText()
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    drawableLeft,
                    SizedBox(
                      width: drawableMargin ?? 0,
                    ),
                    getText()
                  ],
                ),
        ),
      ),
    );
  }

  Widget getText() {
    return  Text(text );


  }
}
