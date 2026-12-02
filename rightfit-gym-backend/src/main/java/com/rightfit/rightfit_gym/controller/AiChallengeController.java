package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.entity.Challenge;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.repository.UserRepository;
import com.rightfit.rightfit_gym.service.AiChallengeService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/ai-challenges")
@RequiredArgsConstructor
public class AiChallengeController {
    private final AiChallengeService aiChallengeService;
    private final UserRepository userRepository;

    @PostMapping("/generate")
    public ResponseEntity<List<Challenge>> generate(Authentication auth) {
        User user = userRepository.findByMobile(auth.getName()).orElseThrow();
        return ResponseEntity.ok(aiChallengeService.generatePersonalizedChallenges(user));
    }
}
