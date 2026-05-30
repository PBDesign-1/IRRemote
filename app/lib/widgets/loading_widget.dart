import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class LoadingWidget extends StatefulWidget {
  const LoadingWidget(this.label, {super.key});

  final String label;

  @override
  State<LoadingWidget> createState() => _LoadingWidgetState();
}

class _LoadingWidgetState extends State<LoadingWidget> {
  Widget pulsingCircle(double size, int delay, {Color? color}) {
    return Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1000),
            color: color ?? Colors.blue,
          ),
        )
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .scale(
          begin: Offset(1.0, 1.0),
          end: Offset(1.2, 1.2),
          delay: Duration(milliseconds: delay),
          duration: Duration(milliseconds: 1000 - delay),
          curve: Curves.easeInOut,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 360,
            height: 360,
            child: OverflowBox(
              child: Stack(
                clipBehavior: Clip.hardEdge,
                alignment: AlignmentGeometry.center,
                children: [
                  pulsingCircle(
                    500,
                    500,
                    color: Theme.of(
                      context,
                    ).colorScheme.secondary.withAlpha(40),
                  ),
                  pulsingCircle(
                    200,
                    200,
                    color: Theme.of(
                      context,
                    ).colorScheme.secondary.withAlpha(180),
                  ),
                  pulsingCircle(
                    100,
                    0,
                    color: Theme.of(
                      context,
                    ).colorScheme.secondary.withAlpha(255),
                  ),
                ],
              ),
            ),
          ),
          Text(widget.label, style: TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}
