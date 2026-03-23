import '../services/skill_match_service.dart';

class AppState {
  static final AppState _instance = AppState._internal();

  factory AppState() {
    return _instance;
  }

  AppState._internal();

  // User Profile Data
  String userName = "";
  String userRole = "";
  String userBio =
      "I build clean and professional Flutter apps for clients. I specialize in cross-platform development using Flutter.";
  String userExperience = "2 Years";
  String userHourlyRate = "\$20/hr";
  double userRating = 4.8;
  int userReviews = 120;
  List<String> userSkills = [];
  List<Map<String, dynamic>> userBadges = [
    {
      "icon": "verified_user",
      "label": "Identity Verified",
      "color": 0xFF4CAF50,
    },
    {"icon": "military_tech", "label": "Top Rated", "color": 0xFFFFC107},
    {"icon": "timer", "label": "On-Time Delivery", "color": 0xFF2196F3},
  ];

  // Mock Project Data (Centralized)
  List<Map<String, dynamic>> allProjects = [
    {
      "id": "p1",
      "title": "Social Media Content",
      "category": "Digital Marketing",
      "budget": "5000",
      "postedBy": "Ahmed",
      "requiredSkills": [
        "Social Media Marketing",
        "Content Writing",
        "Copywriting",
      ],
    },
    {
      "id": "p2",
      "title": "Logo Design for Startup",
      "category": "Graphic Design",
      "budget": "3000",
      "postedBy": "Sarah",
      "requiredSkills": ["Graphic Design", "Logo Design", "Adobe Illustrator"],
    },
    {
      "id": "p3",
      "title": "Flutter App Development",
      "category": "Mobile Dev",
      "budget": "15000",
      "postedBy": "TechCorp",
      "requiredSkills": ["Flutter", "Dart", "Firebase", "UI Design"],
    },
    {
      "id": "p4",
      "title": "Blog Article Writing",
      "category": "Content Writing",
      "budget": "2000",
      "postedBy": "Ali",
      "requiredSkills": ["Content Writing", "SEO", "Research"],
    },
    {
      "id": "p5",
      "title": "E-commerce App UI",
      "category": "Mobile Dev",
      "budget": "8000",
      "postedBy": "FashionHub",
      "requiredSkills": ["Flutter", "UI Design", "Figma"],
    },
    {
      "id": "p6",
      "title": "Website Redesign",
      "category": "Web Development",
      "budget": "12000",
      "postedBy": "WebCo",
      "requiredSkills": ["React", "JavaScript", "HTML/CSS", "Figma"],
    },
    {
      "id": "p7",
      "title": "iOS Mobile App",
      "category": "Mobile Dev",
      "budget": "20000",
      "postedBy": "Apple Store",
      "requiredSkills": ["Swift", "iOS", "Core Data"],
    },
    {
      "id": "p8",
      "title": "Backend API Development",
      "category": "Backend",
      "budget": "18000",
      "postedBy": "StartupXYZ",
      "requiredSkills": ["Node.js", "JavaScript", "MongoDB", "REST API"],
    },
    {
      "id": "p9",
      "title": "Data Visualization Dashboard",
      "category": "Data Science",
      "budget": "10000",
      "postedBy": "Analytics Co",
      "requiredSkills": ["Python", "Data Visualization", "Tableau"],
    },
    {
      "id": "p10",
      "title": "Android App Development",
      "category": "Mobile Dev",
      "budget": "16000",
      "postedBy": "MobileTech",
      "requiredSkills": ["Kotlin", "Android", "Java"],
    },
    {
      "id": "p11",
      "title": "UI/UX Design for SaaS",
      "category": "Design",
      "budget": "7000",
      "postedBy": "SaasVenture",
      "requiredSkills": ["UI/UX Design", "Figma", "Adobe XD"],
    },
    {
      "id": "p12",
      "title": "Database Optimization",
      "category": "Backend",
      "budget": "9000",
      "postedBy": "TechSupport",
      "requiredSkills": ["PostgreSQL", "MySQL", "Database Design"],
    },
    {
      "id": "p13",
      "title": "Cloud Infrastructure Setup",
      "category": "DevOps",
      "budget": "14000",
      "postedBy": "CloudFirst",
      "requiredSkills": ["AWS", "Docker", "CI/CD"],
    },
    {
      "id": "p14",
      "title": "Machine Learning Model",
      "category": "AI/ML",
      "budget": "25000",
      "postedBy": "AILabs",
      "requiredSkills": ["Python", "Machine Learning", "TensorFlow"],
    },
    {
      "id": "p15",
      "title": "Vue.js Single Page App",
      "category": "Web Development",
      "budget": "11000",
      "postedBy": "WebStudio",
      "requiredSkills": ["Vue.js", "JavaScript", "REST API"],
    },
    {
      "id": "p16",
      "title": "Brand Identity Design",
      "category": "Graphic Design",
      "budget": "6000",
      "postedBy": "BrandCo",
      "requiredSkills": ["Logo Design", "Adobe Illustrator", "Typography"],
    },
    {
      "id": "p17",
      "title": "SEO Optimization",
      "category": "Digital Marketing",
      "budget": "4500",
      "postedBy": "MarketingPro",
      "requiredSkills": ["SEO", "Content Writing", "Analytics"],
    },
    {
      "id": "p18",
      "title": "Next.js Full Stack",
      "category": "Web Development",
      "budget": "13000",
      "postedBy": "FullStackCo",
      "requiredSkills": ["Next.js", "React", "Node.js"],
    },
    {
      "id": "p19",
      "title": "Video Editing",
      "category": "Video Production",
      "budget": "3500",
      "postedBy": "MediaHouse",
      "requiredSkills": ["Adobe Premiere", "Video Editing"],
    },
    {
      "id": "p20",
      "title": "Google Cloud Migration",
      "category": "DevOps",
      "budget": "19000",
      "postedBy": "EnterpriseIT",
      "requiredSkills": ["Google Cloud", "Linux", "CI/CD"],
    },
  ];

  // Mock Freelancer Data (for Clients)
  List<Map<String, dynamic>> allFreelancers = [
    {
      "name": "Ali Raza",
      "role": "Flutter Developer",
      "rating": 4.9,
      "reviews": 120,
      "skills": ["Flutter", "Dart", "Firebase", "UI/UX"],
      "image": "https://api.dicebear.com/7.x/avataaars/svg?seed=Ali",
    },
    {
      "name": "Sana Khan",
      "role": "Graphic Designer",
      "rating": 4.8,
      "reviews": 85,
      "skills": ["Logo Design", "Adobe Illustrator", "Photoshop"],
      "image": "https://api.dicebear.com/7.x/avataaars/svg?seed=Sana",
    },
    {
      "name": "Zubair Ahmed",
      "role": "Content Strategist",
      "rating": 4.7,
      "reviews": 54,
      "skills": ["Content Writing", "SEO", "Copywriting"],
      "image": "https://api.dicebear.com/7.x/avataaars/svg?seed=Zubair",
    },
  ];

  // Mock Proposal Data (for Exhibition)
  List<Map<String, String>> receivedProposals = [
    {
      "freelancer": "Ayesha",
      "project": "Social Media Content",
      "status": "Pending",
      "message": "I can create engaging content for your business.",
    },
    {
      "freelancer": "Eman",
      "project": "Logo Design for Startup",
      "status": "Pending",
      "message": "I will design a modern and unique logo.",
    },
    {
      "freelancer": "Rafia",
      "project": "E-commerce UI/UX",
      "status": "Shortlisted",
      "message": "I specialize in high-converting e-commerce designs.",
    },
    {
      "freelancer": "Sidra",
      "project": "Python Scripting",
      "status": "Pending",
      "message": "I can automate your data processing tasks efficiently.",
    },
    {
      "freelancer": "Fatima",
      "project": "SEO Optimization",
      "status": "Pending",
      "message": "I will rank your website on the first page of Google.",
    },
    {
      "freelancer": "Sana",
      "project": "Mobile App Prototype",
      "status": "Pending",
      "message": "I will create a clickable prototype for your idea.",
    },
  ];

  List<Map<String, String>> sentProposals = [
    {
      "client": "TechCorp",
      "project": "Flutter App Development",
      "status": "Submitted",
      "message": "I am an expert in Flutter and can deliver this project.",
    },
    {
      "client": "FashionHub",
      "project": "E-commerce App UI",
      "status": "Hired",
      "message": "I have experience in building e-commerce UIs.",
    },
  ];

  // Logic to calculate match score
  int calculateMatchScore(List<String> projectSkills) {
    return SkillMatchService.calculateMatchScore(userSkills, projectSkills);
  }

  // Task Management
  List<Map<String, dynamic>> userTasks = [
    {
      "id": "t1",
      "title": "Fix Profile Page UI",
      "dueDate": "2024-03-01",
      "status": "In Progress",
    },
    {
      "id": "t2",
      "title": "Implement Firebase Auth",
      "dueDate": "2024-03-05",
      "status": "Pending",
    },
  ];

  void addTask(String title, DateTime dueDate) {
    userTasks.add({
      "id": "t${userTasks.length + 1}",
      "title": title,
      "dueDate": "${dueDate.day}/${dueDate.month}/${dueDate.year}",
      "status": "Pending",
    });
  }

  // Get Top Matches for Freelancer
  List<Map<String, dynamic>> getTopMatchesForFreelancer() {
    List<Map<String, dynamic>> matches = [];
    for (var project in allProjects) {
      int score = calculateMatchScore(
        List<String>.from(project["requiredSkills"]),
      );
      if (score > 0) {
        matches.add({...project, "matchScore": score});
      }
    }
    matches.sort(
      (a, b) => (b["matchScore"] as int).compareTo(a["matchScore"] as int),
    );
    return matches.take(3).toList();
  }

  // Get Top Matches for Client (matched with their active projects)
  List<Map<String, dynamic>> getTopMatchesForClient() {
    // For exhibition, we'll assign some impressive mock scores
    return [
      {
        ...allFreelancers[0],
        "matchScore": 95,
        "recommendation": "Highly Recommended",
      },
      {
        ...allFreelancers[1],
        "matchScore": 82,
        "recommendation": "Highly Recommended",
      },
      {
        ...allFreelancers[2],
        "matchScore": 65,
        "recommendation": "Moderate Match",
      },
    ];
  }

  // Profile update method for convenience
  void updateProfile({
    required String name,
    required String role,
    required String bio,
    required String experience,
    required String hourlyRate,
  }) {
    userName = name;
    userRole = role;
    userBio = bio;
    userExperience = experience;
    userHourlyRate = hourlyRate;
  }

  void updateTaskStatus(String taskId, String newStatus) {
    int index = userTasks.indexWhere((t) => t['id'] == taskId);
    if (index != -1) {
      userTasks[index]['status'] = newStatus;
    }
  }
}
