package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.service.AiProgressService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.security.Principal;
import com.rightfit.rightfit_gym.repository.UserRepository;
import com.rightfit.rightfit_gym.entity.User;
import java.util.Map;

@RestController
@RequestMapping("/api/ai/progress")
public class AiProgressController {

    private final AiProgressService aiProgressService;
    private final UserRepository userRepository;

    public AiProgressController(AiProgressService aiProgressService, UserRepository userRepository) {
        this.aiProgressService = aiProgressService;
        this.userRepository = userRepository;
    }

    @PostMapping("/predict")
    public ResponseEntity<Map<String, Object>> predictProgress(Principal principal) {
        User user = userRepository.findByMobile(principal.getName()).orElseThrow();
        return ResponseEntity.ok(aiProgressService.predictProgress(user.getId()));
    }
}
