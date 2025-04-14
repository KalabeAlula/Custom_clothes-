// import 'package:custom_ware_clothes/Provider/User_Provider.dart';
// import 'package:custom_ware_clothes/Web/features/Landing/LandingPageWeb.dart';
// import 'package:custom_ware_clothes/Provider/User_Provider.dart' as custom;

// import 'package:custom_ware_clothes/widgets/shared/widgets/CustomWidget.dart'; // For TabsWeb
// import 'package:custom_ware_clothes/widgets/text/animated_text_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:google_fonts/google_fonts.dart';

// class WavePainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint =
//         Paint()
//           ..color = Color(0xFFF28C82) // Wave color (pinkish)
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 2;

//     // Draw multiple wave-like lines with extreme fanning effect on the right
//     for (int i = 0; i < 20; i++) {
//       final path = Path();

//       // Extreme fanning: Spread the starting y-coordinate across a larger range
//       double startY =
//           size.height * 0.05 + (i * 30); // Increased spread for extreme fanning
//       path.moveTo(size.width, startY); // Start at the right edge with varying y

//       // First control point: Pull the curve toward the middle with slight convergence
//       path.quadraticBezierTo(
//         size.width * 0.75, // Control point x: 3/4 of the width
//         size.height * 0.4 + (i * 10), // Control point y: Gradual convergence
//         size.width * 0.5, // End point x: Middle of the screen
//         size.height * 0.3 + (i * 10), // End point y: Adjusted for wave height
//       );

//       // Second control point: Continue the curve to the left
//       path.quadraticBezierTo(
//         size.width * 0.50, // Control point x: 1/4 of the width
//         size.height * 0.2 +
//             (i * 40), // Control point y: Adjusted for wave height
//         0, // End point x: Left edge
//         size.height * 0.3 + (i * 10), // End point y: Matches the wave height
//       );

//       canvas.drawPath(path, paint);
//     }
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) {
//     return false;
//   }
// }

// class ServicesAboutSection extends StatelessWidget {
//   const ServicesAboutSection({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(32.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           // "Our Services" Section
//           Text(
//             "Our Services",
//             style: TextStyle(
//               fontSize: 32,
//               fontWeight: FontWeight.bold,
//               color: Colors.red[200],
//               fontFamily: 'Mona Sans',
//             ),
//           ),
//           const SizedBox(height: 24),
//           // Wrap in SingleChildScrollView for responsiveness
//           SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: Row(
//               mainAxisAlignment:
//                   MainAxisAlignment.center, // Center if space allows
//               children: [
//                 _buildServiceCard(
//                   icon: Icons.print,
//                   title: "Custom T-Shirt Printing",
//                   description:
//                       "High-quality digital and screen printing for your custom designs",
//                   onTap: () {
//                     print("Tapped Custom T-Shirt Printing");
//                     // Add navigation or action here if needed
//                   },
//                 ),
//                 const SizedBox(width: 16),
//                 _buildServiceCard(
//                   icon: Icons.brush,
//                   title: "Logo Design",
//                   description:
//                       "Professional logo design services for your brand",
//                   onTap: () {
//                     print("Tapped Logo Design");
//                     // Add navigation or action here if needed
//                   },
//                 ),
//                 const SizedBox(width: 16),
//                 _buildServiceCard(
//                   icon: Icons.inventory,
//                   title: "Bulk Orders",
//                   description:
//                       "Special rates for bulk orders and business merchandise",
//                   onTap: () {
//                     print("Tapped Bulk Orders");
//                     // Add navigation or action here if needed
//                   },
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 48),

//           // "About Us" Section
//           Container(
//             width: double.infinity, // Takes available width
//             constraints: BoxConstraints(
//               maxWidth: 800,
//             ), // Optional: Max width for large screens
//             padding: const EdgeInsets.all(24.0),
//             decoration: BoxDecoration(
//               // color: Colors.grey[900], // Slightly different background
//               borderRadius: BorderRadius.circular(16),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Image.asset(
//                   'assets/logo-transparent.png',
//                   width: 150, // Adjust size as needed
//                   height: 150,
//                 ),
//                 const SizedBox(height: 16),
//                 Text(
//                   "About Us",
//                   style: TextStyle(
//                     fontSize: 28,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.red[200],
//                     fontFamily: 'Mona Sans',
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Text(
//                   "With over a decade of experience in the printing industry, we specialize in delivering high-quality custom printed apparel. Our state-of-the-art printing facility ensures that your designs are reproduced with precision and vibrancy on every garment.",
//                   textAlign: TextAlign.center, // Center align the text
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.red[100],
//                     fontFamily: 'Mona Sans',
//                     height: 1.5,
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Wrap(
//                   // Use Wrap for button responsiveness
//                   spacing: 16, // Horizontal space between buttons
//                   runSpacing: 12, // Vertical space if they wrap
//                   alignment: WrapAlignment.center,
//                   children: [
//                     ElevatedButton.icon(
//                       onPressed: () {
//                         Navigator.pushNamed(context, '/contacts');
//                       },
//                       icon: const Icon(Icons.phone, color: Colors.black),
//                       label: const Text(
//                         "Contact Us",
//                         style: TextStyle(color: Colors.black),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Color(
//                           0xFFF28C82,
//                         ), // Match button color
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 24,
//                           vertical: 12,
//                         ),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                     ),
//                     OutlinedButton.icon(
//                       onPressed: () {
//                         print("Tapped Email Us");
//                         // Add email action here (e.g., using url_launcher)
//                       },
//                       icon: const Icon(Icons.email, color: Colors.red),
//                       label: Text(
//                         "Email Us",
//                         style: TextStyle(color: Colors.red[200]),
//                       ),
//                       style: OutlinedButton.styleFrom(
//                         side: BorderSide(color: Colors.red[200]!),
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 24,
//                           vertical: 12,
//                         ),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Helper method moved inside this widget
//   Widget _buildServiceCard({
//     required IconData icon,
//     required String title,
//     required String description,
//     required VoidCallback onTap,
//   }) {
//     return Container(
//       width: 300, // Fixed width for cards
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             Icon(icon, size: 48, color: Colors.red[200]),
//             const SizedBox(height: 16),
//             Text(
//               title,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.red[200],
//                 fontFamily: 'Mona Sans',
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               description,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.red[100],
//                 fontFamily: 'Mona Sans',
//               ),
//             ),
//             const SizedBox(height: 16),
//             OutlinedButton(
//               onPressed: onTap,
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text("Learn More", style: TextStyle(color: Colors.red[200])),
//                   const SizedBox(width: 8),
//                   Icon(Icons.arrow_forward, size: 16, color: Colors.red[200]),
//                 ],
//               ),
//               style: OutlinedButton.styleFrom(
//                 side: BorderSide(color: Colors.red[200]!),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class PromoSection extends StatelessWidget {
//   const PromoSection({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       height: 400, // Adjust height as needed
//       child: Stack(
//         children: [
//           // Background with wave design
//           Container(
//             child: CustomPaint(
//               size: Size(double.infinity, double.infinity),
//               painter:
//                   WavePainter(), // Make sure WavePainter is defined/imported
//             ),
//           ),
//           // Center the text and button content
//           Center(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 32.0,
//                 vertical: 16.0,
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.start, // Center vertically
//                 crossAxisAlignment:
//                     CrossAxisAlignment.center, // Center horizontally
//                 children: [
//                   Text(
//                     'Cheap. Fast. Better.',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 48,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.red[200],
//                       fontFamily: 'Mona Sans',
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     "Let's build something great together.",
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 24,
//                       color: Colors.red[100],
//                       fontFamily: 'Mona Sans',
//                     ),
//                   ),
//                   const SizedBox(height: 32),
//                   ElevatedButton(
//                     onPressed: () {
//                       Navigator.pushNamed(context, '/contacts');
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Color(0xFFF28C82), // Button color
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 32,
//                         vertical: 16,
//                       ),
//                     ),
//                     child: const Text(
//                       'Contact Us',
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Colors.white,
//                         fontFamily: 'Mona Sans',
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class HeroSection extends StatelessWidget {
//   final List<String> animatedWords;

//   const HeroSection({Key? key, required this.animatedWords}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: <Widget>[
//           SizedBox(height: MediaQuery.of(context).size.height * 0.2),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Text(
//                 'Wear Your ',
//                 style: TextStyle(
//                   fontSize: 48,
//                   fontWeight: FontWeight.bold,
//                   color: Color.fromARGB(255, 239, 154, 154),
//                   fontFamily: 'Mona Sans',
//                 ),
//               ),
//               AnimatedTextWidget(
//                 words: animatedWords,
//                 textStyle: const TextStyle(
//                   fontSize: 48,
//                   fontWeight: FontWeight.bold,
//                   fontFamily: 'Mona Sans',
//                   color: Color.fromARGB(255, 239, 154, 154),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 32),
//           Text(
//             "Express Your Mind, Culture, Team.",
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: 28,
//               color: Colors.red[200],
//               fontFamily: 'Mona Sans',
//               height: 1.4,
//             ),
//           ),
//           const SizedBox(height: 5),
//           Text(
//             "Whatever is on your mind, we'll make sure you can wear it.",
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: 20,
//               color: Colors.red[200],
//               fontFamily: 'Mona Sans',
//               height: 1.4,
//             ),
//           ),
//           const SizedBox(height: 48),
//         ],
//       ),
//     );
//   }
// }

// class LandingNavBar extends ConsumerWidget {
//   const LandingNavBar({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     if (!context.mounted) return const SizedBox.shrink();
//     final authState = ref.watch(custom.authStateProvider);
//     final userProfileAsync = ref.watch(currentUserProvider);

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.black,
//         border: Border(top: BorderSide(color: Colors.grey.shade800)),
//       ),
//       child: Row(
//         children: [
//           Row(
//             children: [
//               Image.asset('assets/logo-transparent.png', width: 40),
//               const SizedBox(width: 8),
//               Text(
//                 'CWC',
//                 style: GoogleFonts.roboto(
//                   fontWeight: FontWeight.bold,
//                   color: Colors.red[200],
//                   fontSize: 20,
//                 ),
//               ),
//             ],
//           ),
//           if (MediaQuery.of(context).size.width > 600) ...[
//             const Spacer(),
//             TabsWeb("Home", route: '/'),
//             const SizedBox(width: 32),
//             TabsWeb("Products", route: '/Products'),
//             const SizedBox(width: 32),
//             TabsWeb("Contacts", route: '/contacts'),
//             const SizedBox(width: 32),
//             TabsWeb("About", route: '/about'),
//             const Spacer(),
//           ],
//           authState.when(
//             loading:
//                 () => const Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 12.0),
//                   child: CircularProgressIndicator(strokeWidth: 2),
//                 ),
//             error:
//                 (error, stack) => Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 12.0),
//                   child: Text(
//                     'Error',
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                 ),
//             data: (user) {
//               if (user != null && user.emailConfirmedAt != null) {
//                 return userProfileAsync.when(
//                   data:
//                       (userProfile) => Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         child: Row(
//                           children: [
//                             Text(
//                               'Hi, ${userProfile?.fullName ?? 'User'}',
//                               style: GoogleFonts.roboto(
//                                 color: Colors.red[200],
//                                 fontSize: 16,
//                               ),
//                             ),
//                             const SizedBox(width: 16),
//                             if (userProfile?.role?.toLowerCase() ==
//                                 'admin') ...[
//                               TabsWeb("Admin", route: '/admin'),
//                               const SizedBox(width: 32),
//                             ],
//                             IconButton(
//                               icon: const Icon(
//                                 Icons.person,
//                                 color: Colors.white,
//                               ),
//                               onPressed: () {
//                                 if (context.mounted) {
//                                   Navigator.pushNamed(context, '/profile');
//                                 }
//                               },
//                               tooltip: 'Profile',
//                             ),
//                           ],
//                         ),
//                       ),
//                   loading:
//                       () => const Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 12.0),
//                         child: CircularProgressIndicator(strokeWidth: 2),
//                       ),
//                   error:
//                       (error, _) => const Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 12.0),
//                         child: Text(
//                           'Profile Error',
//                           style: TextStyle(color: Colors.red),
//                         ),
//                       ),
//                 );
//               } else {
//                 return Row(
//                   children: [
//                     if (MediaQuery.of(context).size.width > 900)
//                       TabsWeb("Login", route: '/login'),
//                     const SizedBox(width: 16),
//                     ElevatedButton.icon(
//                       onPressed: () {
//                         if (context.mounted) {
//                           Navigator.pushNamed(context, '/register');
//                         }
//                       },
//                       icon: const Icon(Icons.login, size: 18),
//                       label: const Text('Sign Up'),
//                       style: ElevatedButton.styleFrom(
//                         foregroundColor: Colors.white,
//                         backgroundColor: Colors.red.withOpacity(0.1),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                     ),
//                   ],
//                 );
//               }
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }
