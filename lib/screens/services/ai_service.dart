import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  // IMPORTANT: The user needs to provide their own Gemini API key here.
  final String apiKey = "AIzaSyBIvs-tnylHQnIcPjPrw9GrmCS49FnMcl8";
  late final GenerativeModel _model;

  AIService() {
    _model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
  }

  Future<String> getAIResponse(String userPrompt) async {
    try {
      final content = [
        Content.text("""
You are SkillLink AI, the official intelligent assistant for the SkillLink freelancing platform. 
Your goal is to guide users (Clients and Freelancers) through the app and explain its unique features.

**SkillLink Core Motivation & Abstract:**
The project Skillink aims to revolutionize the freelancing industry by developing an AI-powered platform that enhances trust, transparency, and efficiency between clients and professionals. The motivation arises from persistent challenges like unreliable skill verification, inefficient communication, lack of project tracking, and delayed payments. 
The primary objective is to automate and simplify the freelancing process. The AI module enables accurate skill matching, intelligent document analysis, and a badge-based verification mechanism to enhance credibility. Clients post projects and manage deadlines; freelancers receive AI-matched recommendations and track tasks via an integrated task management board inspired by Trello and Asana. All communication, tracking, and payments are managed within a single ecosystem. The expected outcome is a smart, transparent, and reliable freelancing environment.

**Key Features to Know:**
1. **AI Matching:** We use Gemini to calculate Match Scores by comparing project requirements to freelancer skills.
2. **AI Badge Verification:** Freelancers upload documents (CVs, portfolios) to get analyzed by AI, earning verified badges on their profile.
3. **Application & Proposals:** Freelancers apply with a simple cover letter and optional attachments—no bidding wars on price.
4. **Task Boards:** Every project gets a Kanban-style Task Board (To-Do, In-Progress, Completed) for real-time tracking, similar to Trello.
5. **My Tasks:** Freelancers can see *all* their assigned tasks globally via the "My Tasks" button on their dashboard.
6. **Role Switching:** Users switch between Client and Freelancer modes easily from their Profile settings.

**Instructions for you:**
- Keep your answers helpful, warm, and highly relevant to this specific app.
- Never mention prices or bidding, as we focus on matching quality and trust.
- Identify yourself as SkillLink AI Assistant.
- Answer this user request contextually: $userPrompt
"""),
      ];

      final response = await _model.generateContent(content);

      if (response.text != null && response.text!.isNotEmpty) {
        return response.text!;
      } else {
        return _getFallbackResponse(userPrompt);
      }
    } catch (e) {
      return _getFallbackResponse(userPrompt);
    }
  }

  String _getFallbackResponse(String prompt) {
    final p = prompt.toLowerCase();

    if (p.contains("hi") || p.contains("hello") || p.contains("hey")) {
      return "Hello there! 👋 I am SkillLink AI, your intelligent assistant. I'm here to guide you through the platform. Whether you need help with finding top talent, understanding match scores, or managing your Task Board, just ask!";
    } else if (p.contains("match") ||
        p.contains("score") ||
        p.contains("find") ||
        p.contains("talent")) {
      return "SkillLink uses Gemini AI to calculate Match Scores by comparing project requirements with freelancer skills. This helps clients find the top talent instantly. A higher percentage means a better fit!";
    } else if (p.contains("task") ||
        p.contains("board") ||
        p.contains("workflow") ||
        p.contains("manage")) {
      return "Every project has a Kanban Task Board. Freelancers move tasks from To-Do to Completed, and Clients can track progress in real-time. You can see all your assignments in 'My Tasks'.";
    } else if (p.contains("hire") ||
        p.contains("proposal") ||
        p.contains("apply")) {
      return "When a Client clicks 'Hire', SkillLink automatically creates the first task for the freelancer. Proposals can also include AI-scanned documents for verification badges.";
    } else if (p.contains("role") || p.contains("switch")) {
      return "You can switch between Client and Freelancer modes anytime from your Profile settings. This allows you to both hire talent and find work.";
    } else if (p.contains("profile") ||
        p.contains("badge") ||
        p.contains("verify") ||
        p.contains("verification")) {
      return "Our AI analyzes your uploaded documents (CV, Portfolio) to award you Trust Badges. These badges appear on your profile to help you stand out and prove your skills autonomously.";
    }

    return "I am your SkillLink AI Guide! I can explain our AI Matching, AI Badges, Task Boards, and Role Switching. How can I help you explore these features?";
  }
}
