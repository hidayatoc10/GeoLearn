import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/views/beranda/beranda_content_view.dart';
import 'package:golearn/views/beranda/beranda_view.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentView extends StatefulWidget {
  const PaymentView({super.key});

  @override
  State<PaymentView> createState() => PaymentViewState();
}

class PaymentViewState extends State<PaymentView> {
  String selected = "Qris";

  Future<void> sendWhatsapp() async {
    final url = Uri.parse(
      "https://wa.me/6281283783952?text=Halo Admin, saya sudah melakukan pembayaran Premium GoLearn",
    );

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Widget paymentInfoCard({required String number, bool showNumber = true}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Harga Normal", style: TextStyle(fontSize: 13)),
              Text("Rp20.000", style: TextStyle(fontSize: 13)),
            ],
          ),

          const SizedBox(height: 10),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Diskon", style: TextStyle(fontSize: 13)),
              Text(
                "-Rp5.000",
                style: TextStyle(fontSize: 13, color: Color(0xff0A2A7A)),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(),

          const SizedBox(height: 8),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Bayar",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                "Rp15.000",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff0A2A7A),
                ),
              ),
            ],
          ),
          if (showNumber) ...[
            const SizedBox(height: 10),

            const Text(
              "Gunakan nomor ini untuk pembayaran",
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Center(
                      child: Text(
                        number,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff0A2A7A),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                ElevatedButton(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: number));

                    ToastService.showToast(
                      // ignore: deprecated_member_use, use_build_context_synchronously
                      context,
                      backgroundColor: const Color(0xff0A2A7A),

                      message: "Nomor berhasil disalin",
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff0A2A7A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    "Salin",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget paymentTile(String title, String image) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),

      decoration: BoxDecoration(
        border: Border.all(
          color: selected == title
              ? const Color(0xff0A2A7A)
              : Colors.grey.shade300,
        ),
        borderRadius: BorderRadius.circular(12),
      ),

      child: RadioListTile(
        activeColor: const Color(0xff0A2A7A),
        value: title,
        groupValue: selected,
        onChanged: (v) {
          setState(() {
            selected = v!;
          });
        },

        title: Row(
          children: [
            Image.asset(image, width: 35),
            const SizedBox(width: 15),
            Text(title),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        centerTitle: true,

        title: Text(
          "Metode Pembayaran",

          style: const TextStyle(
            fontFamily: 'Poppins',

            fontSize: 16,

            fontWeight: FontWeight.w600,

            color: Color(0xFF0A2A7A),
          ),
        ),

        backgroundColor: Colors.transparent,

        elevation: 0,

        scrolledUnderElevation: 0,

        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },

          child: const Icon(
            Icons.arrow_back_ios_new_rounded,

            size: 20,
            color: Color(0xFF0A2A7A),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [
            paymentTile("Gopay", "lib/assets/images/gopay.png"),

            paymentTile("Shopee Pay", "lib/assets/images/shopee.png"),

            paymentTile("Dana", "lib/assets/images/dana.png"),

            paymentTile("Qris", "lib/assets/images/qris.png"),

            const SizedBox(height: 15),

            if (selected == "Dana") paymentInfoCard(number: "081234567890"),

            if (selected == "Gopay") paymentInfoCard(number: "081298765432"),

            if (selected == "Shopee Pay")
              paymentInfoCard(number: "081345678901"),
            if (selected == "Qris") ...[
              paymentInfoCard(number: "", showNumber: false),

              const SizedBox(height: 20),
              Center(
                child: Text(
                  "Scan QRIS berikut untuk pembayaran",
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF0A2A7A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Image.asset("lib/assets/images/icon-3.jpg", height: 250),
            ],

            const SizedBox(height: 30),
            Center(
              child: Column(
                children: [
                  Text(
                    "Kirim Bukti Pembayaran ke Admin GoLearn",
                    style: TextStyle(fontSize: 13, color: Color(0xFF0A2A7A)),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.email, color: Color(0xFF0A2A7A)),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: sendWhatsapp,
                          child: Text(
                            "Admin GoLearn",
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF0A2A7A),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final uid = FirebaseAuth.instance.currentUser!.uid;

                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .set({'premiumStatus': 'pending'}, SetOptions(merge: true));
                if (context.mounted) {
                  ToastService.showToast(
                    context,
                    backgroundColor: const Color(0xFF0A2A7A),
                    message: "Bukti pembayaran berhasil dikirim",
                  );
                }
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const BerandaView()),
                  (route) => false,
                );
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffFFCC33),
              ),

              child: const Text(
                "Konfirmasi Pembayaran",
                style: TextStyle(
                  color: Color(0xff0A2A7A),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
