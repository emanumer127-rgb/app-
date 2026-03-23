// ignore_for_file: deprecated_member_use, prefer_collection_literals, use_super_parameters

import 'package:flutter/material.dart';

class SelectSkillsScreen extends StatefulWidget {
  final List<String> initialSkills;
  final VoidCallback onSkillsSelected;

  const SelectSkillsScreen({
    Key? key,
    this.initialSkills = const [],
    required this.onSkillsSelected,
  }) : super(key: key);

  @override
  State<SelectSkillsScreen> createState() => _SelectSkillsScreenState();
}

class _SelectSkillsScreenState extends State<SelectSkillsScreen> {
  // Available skills categories
  final List<String> availableSkills = [
    // Web Development
    'Flutter',
    'React',
    'Vue.js',
    'Angular',
    'Next.js',
    'JavaScript',
    'TypeScript',
    'HTML/CSS',
    'Node.js',
    'PHP',

    // Mobile Development
    'Swift',
    'Kotlin',
    'React Native',
    'iOS',
    'Android',

    // Backend
    'Python',
    'Java',
    'C#',
    'Ruby',
    'Go',
    'Rust',
    'Asp.NET',

    // Database
    'MySQL',
    'PostgreSQL',
    'MongoDB',
    'Firebase',
    'SQL',

    // DevOps & Cloud
    'AWS',
    'Azure',
    'Google Cloud',
    'Docker',
    'Kubernetes',
    'CI/CD',
    'Linux',

    // Design
    'UI/UX Design',
    'Figma',
    'Adobe XD',
    'Sketch',
    'Photoshop',
    'Illustrator',

    // Data & AI
    'Machine Learning',
    'Data Analysis',
    'Python',
    'TensorFlow',
    'Data Visualization',

    // Other
    'Git',
    'REST API',
    'GraphQL',
    'Testing',
    'Agile',
    'Scrum',
  ].toSet().toList(); // Remove duplicates and convert to list

  late List<String> selectedSkills;
  final TextEditingController _searchController = TextEditingController();
  late List<String> filteredSkills;

  @override
  void initState() {
    super.initState();
    selectedSkills = List.from(widget.initialSkills);
    filteredSkills = List.from(availableSkills);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterSkills(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredSkills = List.from(availableSkills);
      } else {
        filteredSkills = availableSkills
            .where((skill) => skill.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _toggleSkill(String skill) {
    setState(() {
      if (selectedSkills.contains(skill)) {
        selectedSkills.remove(skill);
      } else {
        selectedSkills.add(skill);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Your Skills'), elevation: 0),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterSkills,
              decoration: InputDecoration(
                hintText: 'Search skills...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterSkills('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),

          // Selected skills display
          if (selectedSkills.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selected (${selectedSkills.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: selectedSkills.map((skill) {
                      return Chip(
                        label: Text(skill),
                        onDeleted: () => _toggleSkill(skill),
                        backgroundColor: Theme.of(
                          context,
                        ).primaryColor.withOpacity(0.2),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),

          // Available skills
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Available Skills',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),

          // Skills grid
          Expanded(
            child: filteredSkills.isEmpty
                ? Center(
                    child: Text(
                      'No skills found',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 150,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                      itemCount: filteredSkills.length,
                      itemBuilder: (context, index) {
                        final skill = filteredSkills[index];
                        final isSelected = selectedSkills.contains(skill);

                        return GestureDetector(
                          onTap: () => _toggleSkill(skill),
                          child: Card(
                            elevation: isSelected ? 4 : 1,
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : Colors.white,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (isSelected)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 4.0,
                                        ),
                                        child: Icon(
                                          Icons.check_circle,
                                          color: isSelected
                                              ? Colors.white
                                              : Theme.of(context).primaryColor,
                                        ),
                                      ),
                                    Text(
                                      skill,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.black,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () {
            widget.onSkillsSelected();
            Navigator.pop(context, selectedSkills);
          },
          child: Text('Save Skills (${selectedSkills.length} selected)'),
        ),
      ),
    );
  }
}
