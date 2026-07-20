import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/widgets/shimmer/referral_detail_shimmer.dart';

class ReferralCard extends StatefulWidget {
  final String referredBy;
  final String referralCode;

  const ReferralCard({
    super.key,
    required this.referralCode,
    required this.referredBy,
  });

  @override
  State<ReferralCard> createState() => _ReferralCardState();
}

class _ReferralCardState extends State<ReferralCard> {
  @override
  final TextEditingController referralController = TextEditingController();

  bool isLoading = false;

  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),

        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kode Referral',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0A2A7A),
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'Gunakan kode dibawah untuk mendapatkan bonus akses premium atau bonus XP setiap kali temanmu mendaftar akun atau membeli paket premium!',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              height: 1.6,
              color: Color(0xFF0A2A7A),
            ),
          ),

          SizedBox(height: size.height * 0.025),

          Row(
            children: [
              Expanded(
                child: Container(
                  height: 56,

                  padding: const EdgeInsets.symmetric(horizontal: 18),

                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(18),
                  ),

                  alignment: Alignment.centerLeft,

                  child: Text(
                    widget.referralCode,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: Color(0xFF0A2A7A),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 14),

              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text:
                          'Yuk belajar di GeoLearn pakai kode referral saya: ${widget.referralCode}',
                    ),
                  );

                  ToastService.showToast(
                    // ignore: deprecated_member_use, use_build_context_synchronously
                    context,
                    backgroundColor: const Color(0xFF0A2A7A),
                    message: 'Kode referral berhasil disalin',
                  );
                },

                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 24),

                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xFF0047C7), Color(0xFF033287)],
                    ),
                    borderRadius: BorderRadius.circular(18),

                    boxShadow: [
                      BoxShadow(
                        // ignore: deprecated_member_use, use_build_context_synchronously
                        color: const Color(0xFF0A2A7A).withOpacity(0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: const Center(
                    child: Text(
                      'Salin',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: size.height * 0.025),

          Container(
            width: double.infinity,
            height: 2,
            color: const Color(0xFF0A2A7A),
          ),

          SizedBox(height: size.height * 0.02),
          if (widget.referredBy.isEmpty) ...[
            const Text(
              'Punya kode referral teman?',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0A2A7A),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: referralController,

              style: const TextStyle(fontFamily: 'Poppins'),

              decoration: InputDecoration(
                hintText: 'Masukkan kode referral',

                hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13),

                filled: true,
                fillColor: const Color(0xFFF1F5F9),

                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),

                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        final user = FirebaseAuth.instance.currentUser;

                        final userDoc = await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user!.uid)
                            .get();

                        final myData = userDoc.data()!;

                        /// SUDAH PERNAH
                        if (myData['referredBy'] != null &&
                            myData['referredBy'].toString().isNotEmpty) {
                          ToastService.showToast(
                            context,

                            backgroundColor: Colors.red,

                            message: 'Kamu sudah menggunakan kode referral',
                          );

                          return;
                        }

                        /// CEK KODE
                        final referralQuery = await FirebaseFirestore.instance
                            .collection('users')
                            .where(
                              'referralCode',
                              isEqualTo: referralController.text.trim(),
                            )
                            .get();

                        if (referralQuery.docs.isEmpty) {
                          ToastService.showToast(
                            context,
                            backgroundColor: Colors.red[900]!,

                            message: 'Kode referral tidak ditemukan',
                          );

                          return;
                        }

                        final owner = referralQuery.docs.first;

                        /// TIDAK BOLEH KODE SENDIRI
                        if (owner.id == user.uid) {
                          ToastService.showToast(
                            context,
                            backgroundColor: Colors.red[900]!,

                            message: 'Tidak bisa memakai kode sendiri',
                          );

                          return;
                        }

                        /// SIMPAN REFERRAL SAJA
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.uid)
                            .update({
                              'referredBy': referralController.text.trim(),

                              'isReferralRewarded': false,
                            });

                        referralController.clear();

                        ToastService.showToast(
                          context,

                          backgroundColor: const Color(0xFF0A2A7A),

                          message: 'Kode referral berhasil digunakan 🎉',
                        );
                      },

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A2A7A),

                  elevation: 0,

                  padding: const EdgeInsets.symmetric(vertical: 16),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),

                child: const Text(
                  'Gunakan Kode',

                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,

                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
          if (widget.referredBy.isNotEmpty)
            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: const Color(0xFFE8FFF1),

                borderRadius: BorderRadius.circular(18),
              ),

              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, color: Colors.green),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      'Kamu sudah menggunakan kode referral ${widget.referredBy} 🎉',

                      style: const TextStyle(
                        fontFamily: 'Poppins',

                        fontSize: 12,

                        fontWeight: FontWeight.w600,

                        color: Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: size.height * 0.02),
          InkWell(
            borderRadius: BorderRadius.circular(10),

            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ReferralDetailView(referralCode: widget.referralCode),
                ),
              );
            },

            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Lihat mengenai detail hadiah',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF0A2A7A),
                    ),
                  ),

                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: Color(0xFF0A2A7A),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReferralDetailView extends StatefulWidget {
  final String referralCode;

  const ReferralDetailView({super.key, required this.referralCode});

  @override
  State<ReferralDetailView> createState() => _ReferralDetailViewState();
}

class _ReferralDetailViewState extends State<ReferralDetailView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        leading: InkWell(
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          onTap: () {
            Navigator.pop(context);
          },

          child: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Color(0xFF0A2A7A),
          ),
        ),
        title: const Text(
          'Detail Hadiah Referral',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0A2A7A),
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Pengguna Referral',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0A2A7A),
            ),
          ),

          const SizedBox(height: 16),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where('referredBy', isEqualTo: widget.referralCode)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const ReferralDetailShimmer();
              }

              final users = snapshot.data!.docs;

              /// BELUM ADA
              if (users.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),

                  child: const Center(
                    child: Text(
                      'Belum ada pengguna referral',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,

                physics: const NeverScrollableScrollPhysics(),

                itemCount: users.length,

                itemBuilder: (context, index) {
                  final data = users[index].data() as Map<String, dynamic>;

                  final name = data['name'] ?? 'User';

                  final firstLetter = name
                      .toString()
                      .substring(0, 1)
                      .toUpperCase();

                  final isActive = data['isReferralRewarded'] == true;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),

                    padding: const EdgeInsets.all(14),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(18),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),

                          blurRadius: 10,

                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Row(
                      children: [
                        /// AVATAR
                        CircleAvatar(
                          radius: 24,

                          backgroundColor: const Color(0xFF0A2A7A),

                          child: Text(
                            firstLetter,

                            style: const TextStyle(
                              fontFamily: 'Poppins',

                              fontSize: 18,

                              fontWeight: FontWeight.w700,

                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(width: 14),

                        /// CONTENT
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                name,

                                style: const TextStyle(
                                  fontFamily: 'Poppins',

                                  fontSize: 14,

                                  fontWeight: FontWeight.w700,

                                  color: Color(0xFF111827),
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                isActive ? 'Referral Aktif' : 'Belum Aktif',

                                style: TextStyle(
                                  fontFamily: 'Poppins',

                                  fontSize: 11,

                                  fontWeight: FontWeight.w500,

                                  color: isActive
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),

                        /// STATUS
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),

                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.green.withOpacity(0.12)
                                : Colors.orange.withOpacity(0.12),

                            borderRadius: BorderRadius.circular(30),
                          ),

                          child: Text(
                            isActive ? 'Aktif' : 'Pending',

                            style: TextStyle(
                              fontFamily: 'Poppins',

                              fontSize: 10,

                              fontWeight: FontWeight.w700,

                              color: isActive ? Colors.green : Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
