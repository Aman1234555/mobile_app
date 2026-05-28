import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class NearbyPharmacyScreen extends StatefulWidget {
  const NearbyPharmacyScreen({super.key});

  @override
  State<NearbyPharmacyScreen> createState() => _NearbyPharmacyScreenState();
}

class _NearbyPharmacyScreenState extends State<NearbyPharmacyScreen> {
  String locationText = "Press the button to detect your location.";
  bool isLoading = false;

  // Uses GPS sensor to get user location and open nearby pharmacy search
  Future<void> findNearbyPharmacies() async {
    setState(() {
      isLoading = true;
      locationText = "Checking GPS permission...";
    });

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      setState(() {
        isLoading = false;
        locationText = "Location service is disabled. Please enable GPS.";
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        isLoading = false;
        locationText = "Location permission denied.";
      });
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      isLoading = false;
      locationText =
          "Your Location:\nLatitude: ${position.latitude}\nLongitude: ${position.longitude}";
    });

    final Uri mapUrl = Uri.parse(
      "geo:${position.latitude},${position.longitude}?q=pharmacy",
    );

    await launchUrl(mapUrl, mode: LaunchMode.externalApplication);
  }

  // Opens emergency 24-hour pharmacy search
  Future<void> openEmergencyPharmacySearch() async {
    final Uri emergencyUrl = Uri.parse("geo:0,0?q=24 hour pharmacy near me");

    await launchUrl(emergencyUrl, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: const Text("Nearby Pharmacy"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.local_pharmacy, size: 95, color: Colors.teal),
            const SizedBox(height: 20),
            const Text(
              "Find nearby pharmacies using your current GPS location.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  locationText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 30),
            isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(14),
                      ),
                      onPressed: findNearbyPharmacies,
                      icon: const Icon(Icons.location_on),
                      label: const Text("Find Nearby Pharmacies"),
                    ),
                  ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(14),
                ),
                onPressed: openEmergencyPharmacySearch,
                icon: const Icon(Icons.emergency),
                label: const Text("Emergency 24 Hour Pharmacy"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
