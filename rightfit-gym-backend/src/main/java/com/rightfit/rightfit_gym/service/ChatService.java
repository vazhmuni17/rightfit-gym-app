package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.dto.chat.ChatResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;
import java.util.List;
import java.util.Map;

@Service
public class ChatService {

    @Value("${gemini.api.key:}")
    private String apiKey;

    private static final String GEMINI_API_URL = "https://generativelanguage.googleapis.com/v1/models/gemini-3.6-flash:generateContent?key=";

    private final RestTemplate restTemplate = new RestTemplate();

    private static final String SYSTEM_PROMPT = """
        You are RightFit AI, an intelligent fitness assistant for the RightFit Gym application.
        Your role is to help gym members with fitness, nutrition, workouts, exercise techniques, and healthy lifestyle guidance.
        """;

    public ChatResponse getChatResponse(String userMessage) {
        String msg = userMessage.toLowerCase();
        
        // --- 1. LOCAL FALLBACK LOGIC ---
        // If the API key is clearly invalid (starts with AQ.) or missing, use local logic immediately.
        if (apiKey == null || apiKey.isEmpty() || apiKey.startsWith("AQ.") || apiKey.contains("YOUR_GEMINI_API_KEY")) {
            return new ChatResponse(getLocalResponse(msg));
        }

        try {
            String url = GEMINI_API_URL + apiKey;

            Map<String, Object> requestBody = Map.of(
                "contents", List.of(
                    Map.of("parts", List.of(
                        Map.of("text", SYSTEM_PROMPT + "\n\nUser: " + userMessage)
                    ))
                )
            );

            Map<String, Object> response = restTemplate.postForObject(url, requestBody, Map.class);

            if (response != null && response.containsKey("candidates")) {
                List<Map<String, Object>> candidates = (List<Map<String, Object>>) response.get("candidates");
                if (!candidates.isEmpty()) {
                    Map<String, Object> firstCandidate = candidates.get(0);
                    Map<String, Object> content = (Map<String, Object>) firstCandidate.get("content");
                    List<Map<String, Object>> parts = (List<Map<String, Object>>) content.get("parts");
                    if (!parts.isEmpty()) {
                        String aiText = (String) parts.get(0).get("text");
                        return new ChatResponse(aiText.trim());
                    }
                }
            }

            return new ChatResponse(getLocalResponse(msg)); // Fallback on empty API response

        } catch (Exception e) {
            // --- 2. ERROR CATCH FALLBACK ---
            // If Google returns 401 or any error, don't show the red box, show local advice.
            return new ChatResponse(getLocalResponse(msg));
        }
    }

    private String getLocalResponse(String msg) {
        String base = "[RightFit Local AI]: ";
        
        if (msg.contains("hi") || msg.contains("hello") || msg.contains("hey")) {
            return base + "Hello! I am your RightFit assistant. How can I help you reach your fitness goals today?";
        }
        if (msg.contains("weight loss") || msg.contains("lose weight") || msg.contains("fat loss") || msg.contains("slim")) {
            return base + "For weight loss, I recommend:\n• Focus on a consistent calorie deficit.\n• Aim for 30-45 minutes of cardio 4-5 days a week.\n• Drink at least 3-4 litres of water daily.\n• Prioritize fiber-rich vegetables and lean protein.";
        }
        if (msg.contains("muscle") || msg.contains("gain") || msg.contains("bulk") || msg.contains("strength")) {
            return base + "To build muscle and strength effectively:\n• Train each muscle group 2 times per week.\n• Focus on compound movements like Squats, Deadlifts, and Bench Press.\n• Consume 1.6g to 2.2g of protein per kg of body weight.\n• Progressive overload: try to increase weight or reps every session.";
        }
        if (msg.contains("running") || msg.contains("jogging") || msg.contains("treadmill") || msg.contains("cardio") || msg.contains("hiit")) {
            return base + "Great work on the cardio! To optimize your performance:\n• Ensure you have good quality running shoes to protect your joints.\n• Mix steady-state running with HIIT (High-Intensity Interval Training) for best results.\n• Stay hydrated before, during, and after your session.\n• If running for fat loss, try fasted morning cardio or post-weight training.";
        }
        if (msg.contains("diet") || msg.contains("food") || msg.contains("eat") || msg.contains("nutrition") || msg.contains("meal")) {
            return base + "A professional fitness diet should include:\n• Breakfast: High protein & complex carbs (e.g., Egg whites & Oats).\n• Lunch: Lean protein, greens, and healthy fats.\n• Pre-workout: Fast-digesting carbs (e.g., a Banana).\n• Post-workout: Whey protein or a protein-rich meal for recovery.";
        }
        if (msg.contains("chest") || msg.contains("push up") || msg.contains("bench")) {
            return base + "For a powerful chest, focus on these 4 angles:\n• Flat Bench Press for overall mass.\n• Incline Dumbbell Press for upper chest definition.\n• Cable Crossovers or Flys for inner chest squeeze.\n• Push-ups to failure as a finisher.";
        }
        if (msg.contains("leg") || msg.contains("squat") || msg.contains("deadlift")) {
            return base + "Leg day is critical! Focus on:\n• Barbell Squats (The king of exercises).\n• Romanian Deadlifts for hamstrings.\n• Leg Press for volume.\n• Lunges for balance and core stability.";
        }
        if (msg.contains("arm") || msg.contains("bicep") || msg.contains("tricep")) {
            return base + "To grow your arms:\n• Focus on Triceps (they make up 2/3 of your arm size).\n• Use a mix of heavy curls and high-rep isolation movements.\n• Don't forget forearm training for a complete look.";
        }
        if (msg.contains("water") || msg.contains("drink") || msg.contains("hydrate")) {
            return base + "Hydration is key! Aim for 3-5 litres of water per day. Proper hydration improves muscle performance, joint health, and energy levels.";
        }
        if (msg.contains("thank")) {
            return base + "You're very welcome! Consistency is the secret to success. Keep up the great work and let me know if you need more help!";
        }
        
        return base + "I've noted your activity! While I'm in offline mode, I recommend you continue focusing on proper form and gradual progression. If you have a specific goal like weight loss or muscle gain, feel free to ask!";
    }
}
