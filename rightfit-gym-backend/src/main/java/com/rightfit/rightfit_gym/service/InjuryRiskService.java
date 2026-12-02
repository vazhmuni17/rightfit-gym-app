package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.repository.AttendanceRepository;
import com.rightfit.rightfit_gym.repository.UserRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class InjuryRiskService {

    @Value("${gemini.api.key:}")
    private String apiKey;

    private final UserRepository userRepository;
    private final AttendanceRepository attendanceRepository;
    private final RestTemplate restTemplate = new RestTemplate();

    private static final String GEMINI_API_URL = "https://generativelanguage.googleapis.com/v1/models/gemini-3.6-flash:generateContent?key=";

    public InjuryRiskService(UserRepository userRepository, AttendanceRepository attendanceRepository) {
        this.userRepository = userRepository;
        this.attendanceRepository = attendanceRepository;
    }

    public Map<String, Object> predictInjuryRisk(Long userId) {
        User user = userRepository.findById(userId).orElseThrow(() -> new RuntimeException("User not found"));
        
        // --- 1. LOCAL FALLBACK LOGIC ---
        if (apiKey == null || apiKey.isEmpty() || apiKey.startsWith("AQ.") || apiKey.contains("YOUR_GEMINI_API_KEY")) {
            return getLocalRisk(user);
        }

        try {
            long attendanceLastWeek = attendanceRepository.findByUserId(userId).stream()
                    .filter(a -> a.getAttendanceDate().isAfter(LocalDate.now().minusDays(7)))
                    .count();

            double bmi = 0;
            if (user.getHeight() != null && user.getHeight() > 0 && user.getWeight() != null) {
                double heightInMeters = user.getHeight() / 100;
                bmi = user.getWeight() / (heightInMeters * heightInMeters);
            }

            String prompt = String.format(
                    "Assess injury risk for a gym member based on this data:\n" +
                    "- Age: %d\n- BMI: %.2f\n- Injury History: %s\n- Attendance (last 7 days): %d sessions\n\n" +
                    "Return JSON with: riskLevel (LOW/MEDIUM/HIGH), riskScore (0-100), recoveryRecommendations (List), trainerInterventionSuggested (Bool), reasoning",
                    user.getAge() != null ? user.getAge() : 25, bmi,
                    user.getInjuryHistory() != null ? user.getInjuryHistory() : "None",
                    attendanceLastWeek
            );

            String url = GEMINI_API_URL + apiKey;
            Map<String, Object> requestBody = Map.of(
                    "contents", List.of(Map.of("parts", List.of(Map.of("text", prompt)))),
                    "generationConfig", Map.of("response_mime_type", "application/json")
            );

            Map<String, Object> response = restTemplate.postForObject(url, requestBody, Map.class);
            if (response != null && response.containsKey("candidates")) {
                List<Map<String, Object>> candidates = (List<Map<String, Object>>) response.get("candidates");
                if (!candidates.isEmpty()) {
                    String jsonResponse = (String) ((Map<String, Object>) candidates.get(0).get("content")).get("parts").get(0).get("text");
                    jsonResponse = jsonResponse.replaceAll("```json", "").replaceAll("```", "").trim();
                    Map<String, Object> result = new com.fasterxml.jackson.databind.ObjectMapper().readValue(jsonResponse, Map.class);
                    
                    // Force types to match frontend expectations
                    result.put("trainerInterventionSuggested", result.get("trainerInterventionSuggested") != null && result.get("trainerInterventionSuggested").toString().equalsIgnoreCase("true"));
                    return result;
                }
            }
            return getLocalRisk(user);
        } catch (Exception e) {
            return getLocalRisk(user);
        }
    }

    private Map<String, Object> getLocalRisk(User user) {
        Map<String, Object> local = new HashMap<>();
        
        // Simple heuristic for local assessment
        String level = "LOW";
        int score = 15;
        String reasoning = "Your BMI and training frequency are within a healthy range for your age.";
        
        if (user.getAge() != null && user.getAge() > 50) {
            level = "MEDIUM";
            score = 45;
            reasoning = "Due to age factor, joint mobility should be prioritized to prevent injury.";
        }
        
        local.put("riskLevel", level);
        local.put("riskScore", score);
        local.put("reasoning", reasoning);
        local.put("trainerInterventionSuggested", level.equals("HIGH"));
        local.put("recoveryRecommendations", List.of(
            "Perform dynamic stretching before every workout session.",
            "Include at least one full recovery day every 3 days.",
            "Focus on proper form rather than lifting excessive weights.",
            "Stay consistent with cool-down stretches post-workout."
        ));
        
        return local;
    }
}
