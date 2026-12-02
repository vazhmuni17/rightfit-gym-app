package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.entity.Progress;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.repository.AttendanceRepository;
import com.rightfit.rightfit_gym.repository.ProgressRepository;
import com.rightfit.rightfit_gym.repository.UserRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class AiProgressService {

    @Value("${gemini.api.key:}")
    private String apiKey;

    private final UserRepository userRepository;
    private final ProgressRepository progressRepository;
    private final AttendanceRepository attendanceRepository;
    private final RestTemplate restTemplate = new RestTemplate();

    private static final String GEMINI_API_URL = "https://generativelanguage.googleapis.com/v1/models/gemini-3.6-flash:generateContent?key=";

    public AiProgressService(UserRepository userRepository, ProgressRepository progressRepository, AttendanceRepository attendanceRepository) {
        this.userRepository = userRepository;
        this.progressRepository = progressRepository;
        this.attendanceRepository = attendanceRepository;
    }

    public Map<String, Object> predictProgress(Long userId) {
        User user = userRepository.findById(userId).orElseThrow(() -> new RuntimeException("User not found"));
        
        // --- 1. LOCAL FALLBACK LOGIC ---
        if (apiKey == null || apiKey.isEmpty() || apiKey.startsWith("AQ.") || apiKey.contains("YOUR_GEMINI_API_KEY")) {
            return getLocalPrediction(user);
        }

        try {
            List<Progress> progressHistory = progressRepository.findByUserId(userId);
            long attendanceCount = attendanceRepository.findByUserId(userId).stream()
                    .filter(a -> a.getAttendanceDate().isAfter(LocalDate.now().minusDays(30)))
                    .count();

            String prompt = String.format(
                    "Predict fitness progress for 30 days based on this data:\n" +
                    "- Current Weight: %.2f kg\n" +
                    "- Target Weight: %.2f kg\n" +
                    "- Fitness Goal: %s\n" +
                    "- Attendance (last 30 days): %d sessions\n" +
                    "- Recent Progress History: %s\n\n" +
                    "Provide the response strictly in JSON format with these fields: " +
                    "expectedWeightAfter30Days, expectedProgressPercentage, recommendedWeeklyAttendance, improvementSuggestions (List), isTargetUnrealistic, warningMessage",
                    user.getWeight(),
                    user.getTargetWeight() != null ? user.getTargetWeight() : 0.0,
                    user.getFitnessGoal(),
                    attendanceCount,
                    progressHistory.stream()
                            .map(p -> p.getProgressDate() + ": " + p.getWeight() + "kg")
                            .collect(Collectors.joining(", "))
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
                    // Ensure the JSON doesn't contain backticks or "json" prefix
                    jsonResponse = jsonResponse.replaceAll("```json", "").replaceAll("```", "").trim();
                    Map<String, Object> result = new com.fasterxml.jackson.databind.ObjectMapper().readValue(jsonResponse, Map.class);
                    
                    // Force types to match frontend expectations
                    result.put("isTargetUnrealistic", result.get("isTargetUnrealistic") != null && result.get("isTargetUnrealistic").toString().equalsIgnoreCase("true"));
                    return result;
                }
            }
            return getLocalPrediction(user);
        } catch (Exception e) {
            return getLocalPrediction(user);
        }
    }

    private Map<String, Object> getLocalPrediction(User user) {
        double currentWeight = user.getWeight() != null ? user.getWeight() : 75.0;
        double targetWeight = user.getTargetWeight() != null ? user.getTargetWeight() : currentWeight;
        
        double prediction = currentWeight;
        if (targetWeight < currentWeight) prediction = currentWeight - 1.5; // Estimated 1.5kg loss
        else if (targetWeight > currentWeight) prediction = currentWeight + 1.0; // Estimated 1kg gain
        
        Map<String, Object> local = new HashMap<>();
        local.put("expectedWeightAfter30Days", prediction);
        local.put("expectedProgressPercentage", 25);
        local.put("recommendedWeeklyAttendance", 4);
        local.put("improvementSuggestions", List.of(
            "Maintain a consistent workout schedule of 4 days per week.",
            "Prioritize high-protein meals to support muscle recovery.",
            "Ensure you get at least 7-8 hours of quality sleep.",
            "Stay hydrated by drinking at least 3 litres of water daily."
        ));
        local.put("isTargetUnrealistic", false);
        local.put("warningMessage", "");
        local.put("info", "Note: This is a standard estimation. Connect to Google AI for personalized results.");
        
        return local;
    }
}
