// lib/Screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile2025/constants.dart';
import 'package:mobile2025/Entites/User.dart';
import 'package:mobile2025/bloc/authentication/authentication_bloc.dart';
import 'package:mobile2025/components/rounded_button.dart';
import 'package:mobile2025/Screens/favorites_page.dart';
import 'package:mobile2025/Screens/StatScreen.dart';
// 1. NOUVEL IMPORT (Module Amine)
import 'package:mobile2025/Screens/content_screen.dart';
// 2. NOUVEL IMPORT : écran de découverte YouTube
import 'package:mobile2025/Screens/discover/discover_music_screen.dart';
class HomeScreen extends StatefulWidget {
  final User user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String str = '';

  // Resolve the correct image provider for the user's avatar.
  // - Network URL  -> NetworkImage
  // - Local/asset  -> AssetImage
  // - Null/empty   -> default asset avatar
  ImageProvider _resolveAvatar(String? avatar) {
    if (avatar == null || avatar.isEmpty) {
      return const AssetImage("lib/assets/images/default_avatar.png");
    }
    if (avatar.startsWith('http://') || avatar.startsWith('https://')) {
      return NetworkImage(avatar);
    }
    return AssetImage(avatar);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthenticationBloc, AuthenticationState>(
      listener: (context, state) {
        if (state is AuthenticationLogOutState) {
          Navigator.popUntil(context, ModalRoute.withName('/'));
        }
      },
      child: Scaffold(
        // Fond clair pour cet écran
        backgroundColor: const Color(0xFFF9F9FF),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

              // 🟢 PHOTO DE PROFIL (avatar)
              CircleAvatar(
                radius: 70,
                backgroundColor: Colors.grey[200],
                backgroundImage: _resolveAvatar(widget.user.avatar),
              ),

              const SizedBox(height: 20),

              // 🟢 TEXTE HELLO
              const Text(
                'Hello',
                style: TextStyle(
                  fontSize: 80.0,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryColor,
                ),
              ),

              // 🟢 NOM UTILISATEUR
              Text(
                '${widget.user.name},',
                style: const TextStyle(
                  fontSize: 50.0,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 32),

              // 🟣 BOUTON MON PROFIL (Module Islem)
              RoundedButton(
                text: "MON PROFIL",
                color: Colors.deepPurple,
                textColor: Colors.white,
                press: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StatScreen(user: widget.user),
                    ),
                  );
                },
              ),
              
              // 🟣 BOUTON MES FAVORIS (Module Yosser)
              RoundedButton(
                text: "MES FAVORIS",
                color: Colors.deepPurple, // Couleur distinctive
                textColor: Colors.white,
                press: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FavoritesPage(userId: widget.user.id),
                    ),
                  );
                },
              ),

	              // 2. NOUVEAU BOUTON : GÉRER LE CONTENU (Module Amine)
	              RoundedButton(
	                text: "GÉRER LE CONTENU",
	                color: Colors.deepPurple, 
	                textColor: Colors.white,
	                press: () {
	                  Navigator.push(
	                    context,
	                    MaterialPageRoute(
	                      // 3. CORRECTION : Doit être ContentScreen (Majuscule)
	                      builder: (_) => const ContentScreen(), 
	                    ),
	                  );
	                },
	              ),

	              // 3. NOUVEAU BOUTON : DÉCOUVRIR MUSIQUE YOUTUBE
	              RoundedButton(
	                text: "DÉCOUVRIR MUSIQUE YOUTUBE",
	                color: Colors.deepPurple,
	                textColor: Colors.white,
	                press: () {
	                  Navigator.push(
	                    context,
	                    MaterialPageRoute(
			                      builder: (_) => DiscoverMusicScreen(userId: widget.user.id),
	                    ),
	                  );
	                },
	              ),
	              // ---------------------------------------------

              const SizedBox(height: 20),
              Text(str, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
            ],
          ),
        ),
        ),

        // 🟢 BOUTON LOGOUT
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            context.read<AuthenticationBloc>().add(AuthenticationLogOutEvent());
          },
          label: const Text('Log Out'),
          backgroundColor: Colors.grey[300],
          foregroundColor: Colors.black,
        ),
      ),
    );
  }
}