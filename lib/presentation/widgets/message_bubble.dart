import 'package:flutter/material.dart';
import 'package:get/get.dart'; // 👈 Get import zaroori hai
import '../../core/constants/app_colors.dart';
import '../../core/di/dependency_injection.dart';
import '../../core/utils/responsive_util.dart';
import '../../core/utils/date_util.dart';
import '../../domain/models/message.dart';
import '../controllers/chat_controller.dart'; // 👈 Controller import karein

class MessageBubble extends StatelessWidget {
  final Message message;

  const MessageBubble({
    Key? key,
    required this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final isSentByMe = message.isSentByMe;
    final chatController = getIt<ChatController>();
    // 🔍 Controller ko find karein taake Net Status check kar sakein

    return Align(
      alignment: isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: responsive.wp(4),
          vertical: responsive.hp(0.5),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: responsive.wp(4),
          vertical: responsive.hp(1.2),
        ),
        constraints: BoxConstraints(
          maxWidth: responsive.wp(75),
        ),
        decoration: BoxDecoration(
          color: isSentByMe
              ? AppColors.sentMessageBg
              : AppColors.receivedMessageBg,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(responsive.wp(4)),
            topRight: Radius.circular(responsive.wp(4)),
            bottomLeft: isSentByMe
                ? Radius.circular(responsive.wp(4))
                : Radius.zero,
            bottomRight: isSentByMe
                ? Radius.zero
                : Radius.circular(responsive.wp(4)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.messageText,
              style: TextStyle(
                fontSize: responsive.sp(15),
                color: isSentByMe
                    ? AppColors.sentMessageText
                    : AppColors.receivedMessageText,
              ),
            ),
            SizedBox(height: responsive.hp(0.5)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateUtil.formatMessageTime(message.timestamp),
                  style: TextStyle(
                    fontSize: responsive.sp(11),
                    color: isSentByMe
                        ? AppColors.textLight
                        : AppColors.textSecondary,
                  ),
                ),
                if (isSentByMe) ...[
                  SizedBox(width: responsive.wp(1)),

                  // ✨ REAL LOGIC YAHAN HAI
                  //Hum Obx use karenge taake jaise hi Net on/off ho, Icon badal jaye
                  Obx(() {
                    bool isOnline = chatController.isDeviceOnline.value;

                    // 1. Agar Read ho gaya -> Blue Ticks
                    if (message.isRead) {
                      return Icon(Icons.done_all, size: responsive.sp(14), color: Colors.blue);
                    }

                    // 2. Agar Deliver ho gaya -> Double Gray
                    if (message.isDelivered) {
                      return Icon(Icons.done_all, size: responsive.sp(14), color: Colors.grey);
                    }

                    // 3. Agar Server par confirmed hai -> Single Tick
                    if (message.isSent) {
                      return Icon(Icons.done, size: responsive.sp(14), color: Colors.grey);
                    }

                    // 4. 🔥 CASE: Message Pending hai (isSent == false)
                    // Yahan hum trick lagayenge:
                    if (isOnline) {
                      // Agar Net ON hai: To Tick dikhao (Optimistic UI - No Flicker)
                      return Icon(Icons.done, size: responsive.sp(14), color: Colors.grey);
                    } else {
                      // Agar Net OFF hai: To Clock dikhao (Correct Offline State)
                      return Icon(Icons.access_time_rounded, size: responsive.sp(14), color: Colors.grey);
                    }
                  }),

                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}