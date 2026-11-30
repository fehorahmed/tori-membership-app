import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dialogs.dart';
import 'state.dart';
import 'services/member_qr.dart';

Future<void> showMyQr(BuildContext context, ToriState state) => openPage<void>(
    context, state, state.tr('My QR', 'আমার QR'), (_) => MyQrPage(state: state),
    accent: const Color(0xFF0891B2));

class MyQrPage extends StatelessWidget {
  final ToriState state;
  const MyQrPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final memberNo = s.profile.mfiId.trim();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        Text(s.profile.fullName,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(s.isAgent
            ? s.tr('Agent QR', 'এজেন্ট QR')
            : s.tr('Member QR', 'মেম্বার QR')),
        const SizedBox(height: 20),
        if (memberNo.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: QrImageView(
                data: MemberQr.encode(memberNo),
                size: 240,
                backgroundColor: Colors.white,
                padding: const EdgeInsets.all(12),
                semanticsLabel: s.tr(
                    'Your Tori Member QR code', 'আপনার Tori Member QR কোড')),
          ),
          const SizedBox(height: 16),
          SelectableText('${s.tr('Member ID', 'মেম্বার আইডি')}: $memberNo'),
          const SizedBox(height: 16),
          Text(
              s.isAgent
                  ? s.tr('Show this QR to a member for Agent Cash-out.',
                      'এজেন্ট ক্যাশ আউটের জন্য মেম্বারকে এই QR দেখান।')
                  : s.tr('Show this QR to an agent for Member Cash-in.',
                      'মেম্বার ক্যাশ ইনের জন্য এজেন্টকে এই QR দেখান।'),
              textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(
              s.tr(
                  'Scanning only selects the recipient. Review and PIN confirmation are required to complete a transaction.',
                  'স্ক্যান করলে শুধু প্রাপক নির্বাচন হবে। লেনদেন সম্পন্ন করতে তথ্য যাচাই ও পিন দিয়ে নিশ্চিত করতে হবে।'),
              textAlign: TextAlign.center),
        ] else
          Text(s.tr(
              'Your Member ID is not assigned yet. Refresh your profile and try again.',
              'আপনার মেম্বার আইডি এখনো দেওয়া হয়নি। প্রোফাইল রিফ্রেশ করে আবার চেষ্টা করুন।')),
      ]),
    );
  }
}
