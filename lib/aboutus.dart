import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  final String phoneNumber = "7433858576";
  final String whatsappNumber = "7433858576";
  final String locationUrl =
      "https://www.google.com/maps?s=web&rlz=1C1ONGR_en-GBIN1079IN1080&sca_esv=07244f2404158725&lqi=CgtiaG9vbWkgZ29sZEiopfm-7JWAgAhaFRAAEAEYABgBIgtiaG9vbWkgZ29sZJIBB2pld2VsZXKqATQQATIfEAEiG5CjGm4l_K-80I5BWx9-wzFwT7aUa7rKY7jhQzIPEAIiC2Job29taSBnb2xk&phdesc=9wUCYIRRUao&vet=12ahUKEwjr5eGSsKWNAxWARzABHWAVKQUQ1YkKegQIIBAB..i&cs=1&um=1&ie=UTF-8&fb=1&gl=in&sa=X&geocode=KZ-1pejwhl45MT6xEiq_aqHf&daddr=Jagdish+Park+Society+Part-2,+Shop+No:+12/1,Near+Beti+Bachao+Circle,+80+Feet+Road,+Khodiyar+Nagar,+Ahmedabad,+Gujarat+382415";
  final String facebookUrl = "https://www.facebook.com/Bhumi Gold";
  final String instagramUrl = "https://www.instagram.com/bhumigold_offical/";
  final String email = "bhumigold833@email.com";

  void _showDialog(BuildContext context, VoidCallback onConfirm, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
          TextButton(onPressed: onConfirm, child: Text(title)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About Us"),
        backgroundColor: Colors.blue[800], // deep blue app bar
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Company Information Section
            // Company Information Section
            _buildInfoSection(
              title: "About Bhumi Gold Jewellers",
              content:
                  "Bhumi Gold Jewellers is a trusted name in fine jewelry, known for exquisite craftsmanship, timeless designs, and purity you can trust. With a rich legacy in the art of jewelry making, we specialize in creating ornaments that celebrate every occasion with elegance and grace.\n\nFrom traditional masterpieces to modern styles, Bhumi Gold Jewellers brings you an exclusive collection that reflects beauty, trust, and tradition — all in one place.",
            ),

            _buildInfoSection(
              title: "Our Craftsmanship",
              content:
                  "• Handcrafted Gold & Diamond Jewelry\n• Customized Ornament Designs\n• Traditional & Contemporary Collections\n• Assured Purity and Hallmark Certification\n• Expert Guidance and Design Consultation\n• Personalized Service and After-Sales Support",
            ),

            _buildInfoSection(
              title: "Privacy Policy",
              content:
                  "At Bhumi Gold Jewellers, we value your trust and are committed to protecting your privacy:\n\n• We collect only basic information necessary for communication and customer service\n• Your personal data is stored securely and used only for authorized purposes\n• We do not share your information with third parties without consent\n• You may request to view or delete your information anytime\n• Our app uses standard security measures to ensure safe usage\n• For detailed privacy concerns, please contact our support team",
            ),

            _buildInfoSection(
              title: "Terms and Conditions",
              content:
                  "By using the Bhumi Gold Jewellers app, you agree to the following terms:\n\n• This app is intended solely for viewing and exploring Bhumi Gold’s jewelry collections\n• Product images and details are for showcase and informational purposes only\n• Prices and availability are subject to in-store confirmation\n• Users are responsible for maintaining confidentiality of their account information\n• We reserve the right to update or modify content and terms without prior notice\n• All disputes are subject to local jurisdiction within India",
            ),

            const SizedBox(height: 20),
            const Text(
              "Contact Us",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            // 📞 Call
            _buildActionContainer(
              icon: Icons.call,
              label: "Call",
              context: context,
              onTap: () {
                _showDialog(context, () async {
                  final Uri callUri = Uri(scheme: "tel", path: phoneNumber);
                  if (await canLaunchUrl(callUri)) {
                    launchUrl(callUri);
                  }
                }, "Call");
              },
            ),

            // 💬 WhatsApp
            _buildActionContainer(
              icon: Icons.chat,
              label: "WhatsApp",
              context: context,
              onTap: () {
                _showDialog(context, () async {
                  final Uri whatsappUri =
                      Uri.parse("https://wa.me/$whatsappNumber");
                  if (await canLaunchUrl(whatsappUri)) {
                    launchUrl(whatsappUri);
                  }
                }, "WhatsApp");
              },
            ),

            // 📍 Location
            _buildActionContainer(
              icon: Icons.location_on,
              label: "Location",
              context: context,
              onTap: () async {
                final Uri mapUri = Uri.parse(locationUrl);
                if (await canLaunchUrl(mapUri)) {
                  launchUrl(mapUri);
                }
              },
            ),

            // 📘 Facebook
            _buildActionContainer(
              icon: Icons.facebook,
              label: "Facebook",
              context: context,
              onTap: () async {
                final Uri fbUri = Uri.parse(facebookUrl);
                if (await canLaunchUrl(fbUri)) {
                  launchUrl(fbUri);
                }
              },
            ),

            // 📷 Instagram
            _buildActionContainer(
              icon: Icons.camera_alt,
              label: "Instagram",
              context: context,
              onTap: () async {
                final Uri instaUri = Uri.parse(instagramUrl);
                if (await canLaunchUrl(instaUri)) {
                  launchUrl(instaUri);
                }
              },
            ),

            // ✉️ Email
            _buildActionContainer(
              icon: Icons.email,
              label: "Email",
              context: context,
              onTap: () async {
                final Uri emailUri = Uri(
                  scheme: "mailto",
                  path: email,
                  query: "subject=Hello&body=Type your message here...",
                );
                if (await canLaunchUrl(emailUri)) {
                  launchUrl(emailUri);
                }
              },
            ),
          ],
        ),
      ),
      backgroundColor: Colors.blue[50],
    );
  }

  Widget _buildInfoSection({
    required String title,
    required String content,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 16,
              height: 1.5,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionContainer({
    required IconData icon,
    required String label,
    required BuildContext context,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white70,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 30, color: Colors.blue),
            const SizedBox(width: 16),
            Text(label, style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
