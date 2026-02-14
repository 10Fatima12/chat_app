import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_util.dart';
import '../../core/utils/date_util.dart';
import '../../domain/models/user.dart';
import '../../domain/models/message.dart'; // Naya import

class UserTile extends StatelessWidget {
  final User user;
  final Message? lastMessageObject; // Text ki jagah object liya hai ticks ke liye
  final DateTime? lastMessageTime;
  final int unreadCount;
  final String currentUserId; // Ticks check karne ke liye zaroori hai
  final VoidCallback onTap;

  const UserTile({
    Key? key,
    required this.user,
    this.lastMessageObject,
    this.lastMessageTime,
    this.unreadCount = 0,
    required this.currentUserId,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.wp(4),
          vertical: responsive.hp(1.5),
        ),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.borderLight,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            // User Avatar (Original logic preserved)
            Stack(
              children: [
                CircleAvatar(
                  radius: responsive.wp(7),
                  backgroundColor: AppColors.primary,
                  backgroundImage: (user.profileImagePath != null &&
                      user.profileImagePath!.isNotEmpty &&
                      File(user.profileImagePath!).existsSync())
                      ? FileImage(File(user.profileImagePath!))
                      : null,
                  child: (user.profileImagePath == null ||
                      user.profileImagePath!.isEmpty ||
                      !File(user.profileImagePath!).existsSync())
                      ? Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : "?",
                    style: TextStyle(
                      fontSize: responsive.sp(20),
                      fontWeight: FontWeight.bold,
                      color: AppColors.textWhite,
                    ),
                  )
                      : null,
                ),
                if (user.isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: responsive.wp(3.5),
                      height: responsive.wp(3.5),
                      decoration: BoxDecoration(
                        color: AppColors.online,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.cardBackground,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: responsive.wp(3)),

            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: TextStyle(
                      fontSize: responsive.sp(16),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: responsive.hp(0.5)),

                  // --- NEW SUBTITLE LOGIC WITH TICKS ---
                  Row(
                    children: [
                      // Agar message maine bheja hai, tabhi ticks dikhayein
                      if (lastMessageObject != null && lastMessageObject!.senderId == currentUserId) ...[

                        // ✅ PURANE ICON KI JAGAH YE BUILDER ADD KAREIN:
                        Builder(
                          builder: (context) {
                            // 1. Blue Ticks (Read)
                            if (lastMessageObject!.isRead) {
                              return Icon(Icons.done_all, size: responsive.sp(16), color: Colors.blue);
                            }

                            // 2. Double Gray Ticks (Delivered)
                            if (lastMessageObject!.isDelivered) {
                              return Icon(Icons.done_all, size: responsive.sp(16), color: AppColors.textSecondary);
                            }

                            // 3. Single Gray Tick (Sent to server)
                            if (lastMessageObject!.isSent) {
                              return Icon(Icons.done, size: responsive.sp(16), color: AppColors.textSecondary);
                            }

                            // 4. Clock (Pending/Offline)
                            return Icon(Icons.access_time_rounded, size: responsive.sp(14), color: AppColors.textSecondary);
                          },
                        ),

                        SizedBox(width: responsive.wp(1)),
                      ],
                      Expanded(
                        child: Text(
                          lastMessageObject?.messageText ?? " ",
                          style: TextStyle(
                            fontSize: responsive.sp(14),
                            fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
                            color: unreadCount > 0 ? AppColors.textPrimary : AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Time and Badge (Original logic preserved)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (lastMessageTime != null)
                  Text(
                    DateUtil.formatChatListTime(lastMessageTime!),
                    style: TextStyle(
                      fontSize: responsive.sp(12),
                      color: unreadCount > 0 ? AppColors.primary : AppColors.textSecondary,
                    ),
                  ),
                if (unreadCount > 0) ...[
                  SizedBox(height: responsive.hp(0.5)),
                  Container(
                    padding: EdgeInsets.all(responsive.wp(1.5)),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    constraints: BoxConstraints(
                      minWidth: responsive.wp(5),
                      minHeight: responsive.wp(5),
                    ),
                    child: Center(
                      child: Text(
                        unreadCount > 99 ? '99+' : unreadCount.toString(),
                        style: TextStyle(
                          fontSize: responsive.sp(10),
                          fontWeight: FontWeight.bold,
                          color: AppColors.textWhite,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import '../../core/constants/app_colors.dart';
// import '../../core/utils/responsive_util.dart';
// import '../../core/utils/date_util.dart';
// import '../../domain/models/user.dart';
// import 'dart:io';
//
// class UserTile extends StatelessWidget {
//   final User user;
//   final String? lastMessage;
//   final DateTime? lastMessageTime;
//   final int unreadCount;
//   final VoidCallback onTap;
//
//   const UserTile({
//     Key? key,
//     required this.user,
//     this.lastMessage,
//     this.lastMessageTime,
//     this.unreadCount = 0,
//     required this.onTap,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = context.responsive;
//
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(
//           horizontal: responsive.wp(4),
//           vertical: responsive.hp(1.5),
//         ),
//         decoration: const BoxDecoration(
//           border: Border(
//             bottom: BorderSide(
//               color: AppColors.borderLight,
//               width: 1,
//             ),
//           ),
//         ),
//         child: Row(
//           children: [
//             // User Avatar
//             // User Avatar (Is section ko replace karein)
//             Stack(
//               children: [
//                 CircleAvatar(
//                   radius: responsive.wp(7),
//                   backgroundColor: AppColors.primary,
//                   // 📂 Step 1: Check karein ke path null nahi hai aur File asli mein storage mein hai
//                   backgroundImage: (user.profileImagePath != null &&
//                       user.profileImagePath!.isNotEmpty &&
//                       File(user.profileImagePath!).existsSync())
//                       ? FileImage(File(user.profileImagePath!))
//                       : null,
//
//                   // 🛠️ Step 2: Agar file nahi milti (doosre device par), to Initial letter dikhayein
//                   child: (user.profileImagePath == null ||
//                       user.profileImagePath!.isEmpty ||
//                       !File(user.profileImagePath!).existsSync())
//                       ? Text(
//                     user.name.isNotEmpty ? user.name[0].toUpperCase() : "?",
//                     style: TextStyle(
//                       fontSize: responsive.sp(20),
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.textWhite,
//                     ),
//                   )
//                       : null,
//                 ),
//                 // Online indicator
//                 if (user.isOnline)
//                   Positioned(
//                     bottom: 0,
//                     right: 0,
//                     child: Container(
//                       width: responsive.wp(3.5),
//                       height: responsive.wp(3.5),
//                       decoration: BoxDecoration(
//                         color: AppColors.online,
//                         shape: BoxShape.circle,
//                         border: Border.all(
//                           color: AppColors.cardBackground,
//                           width: 2,
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//             SizedBox(width: responsive.wp(3)),
//
//             // User Info
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     user.name,
//                     style: TextStyle(
//                       fontSize: responsive.sp(16),
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   SizedBox(height: responsive.hp(0.5)),
//                   Text(
//                     lastMessage ?? user.email,
//                     style: TextStyle(
//                       fontSize: responsive.sp(14),
//                       color: AppColors.textSecondary,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//               ),
//             ),
//
//             // Time and Badge
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: [
//                 if (lastMessageTime != null)
//                   Text(
//                     DateUtil.formatChatListTime(lastMessageTime!),
//                     style: TextStyle(
//                       fontSize: responsive.sp(12),
//                       color: AppColors.textSecondary,
//                     ),
//                   ),
//                 if (unreadCount > 0) ...[
//                   SizedBox(height: responsive.hp(0.5)),
//                   Container(
//                     padding: EdgeInsets.all(responsive.wp(1.5)),
//                     decoration: const BoxDecoration(
//                       color: AppColors.primary,
//                       shape: BoxShape.circle,
//                     ),
//                     constraints: BoxConstraints(
//                       minWidth: responsive.wp(5),
//                       minHeight: responsive.wp(5),
//                     ),
//                     child: Center(
//                       child: Text(
//                         unreadCount > 99 ? '99+' : unreadCount.toString(),
//                         style: TextStyle(
//                           fontSize: responsive.sp(10),
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.textWhite,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }