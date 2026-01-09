import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:flutter/material.dart';

class CitySelectionScreen extends StatefulWidget {
  final String title;
  final List<Map<String, String>> allCities;
  final String? excludedCity;

  const CitySelectionScreen({
    super.key,
    required this.title,
    required this.allCities,
    this.excludedCity,
  });

  @override
  _CitySelectionScreenState createState() => _CitySelectionScreenState();
}

class _CitySelectionScreenState extends State<CitySelectionScreen> {
  late List<Map<String, String>> _filteredCities;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _applyCityFilter();
    _searchController.addListener(_applyCityFilter);
  }

  void _applyCityFilter() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCities = widget.allCities.where((city) {
        final englishName = city['english']!.toLowerCase();
        final isExcluded = city['english'] == widget.excludedCity;
        return !isExcluded && englishName.contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getCityNameForDisplay(Map<String, String> city) {
    return city['english']!;
  }

  @override
  Widget build(BuildContext context) {
    const String searchCityHintText = 'Search City';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: TextStyle(color: kWhiteColor),
        ),
        backgroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: kWhiteColor),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: kHorizontalPadding, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: searchCityHintText,
                hintStyle: TextStyle(color: kWhiteColor.withOpacity(0.7)),
                filled: true,
                fillColor: kWhiteColor.withOpacity(0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.search, color: kWhiteColor),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: kWhiteColor),
                        onPressed: () {
                          _searchController.clear();
                          _applyCityFilter();
                        },
                      )
                    : null,
              ),
              style: const TextStyle(color: kWhiteColor),
              cursorColor: kWhiteColor,
            ),
          ),
        ),
      ),
      body: ListView.builder(
        itemCount: _filteredCities.length,
        itemBuilder: (context, index) {
          final city = _filteredCities[index];
          return Column(
            children: [
              ListTile(
                title: Text(
                  _getCityNameForDisplay(city),
                  style: const TextStyle(fontSize: 16),
                ),
                onTap: () {
                  Navigator.pop(context, city);
                },
              ),
              const Divider(height: 1),
            ],
          );
        },
      ),
    );
  }
}
