package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.entity.GymConfig;
import com.rightfit.rightfit_gym.repository.GymConfigRepository;
import com.rightfit.rightfit_gym.repository.UserRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/public")
public class PublicController {

    private final UserRepository userRepository;
    private final GymConfigRepository configRepo;

    public PublicController(UserRepository userRepository, GymConfigRepository configRepo) {
        this.userRepository = userRepository;
        this.configRepo = configRepo;
    }

    @GetMapping("/gym-info")
    public ResponseEntity<?> getGymInfo() {
        GymConfig config = configRepo.findById(1L).orElse(new GymConfig());
        return ResponseEntity.ok(Map.of(
                "name", config.getGymName(),
                "logo", config.getLogoUrl() != null ? config.getLogoUrl() : "",
                "splash", config.getSplashImageUrl() != null ? config.getSplashImageUrl() : "",
                "onboarding", config.getOnboardingImageUrl() != null ? config.getOnboardingImageUrl() : ""
        ));
    }
}
