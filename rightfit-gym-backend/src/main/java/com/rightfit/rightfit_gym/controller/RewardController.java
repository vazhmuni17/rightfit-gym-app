package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.challenge.RewardSummaryDto;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.repository.UserRepository;
import com.rightfit.rightfit_gym.service.RewardService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/rewards")
@RequiredArgsConstructor
public class RewardController {
    private final RewardService rewardService;
    private final UserRepository userRepository;

    @GetMapping("/summary")
    public ResponseEntity<RewardSummaryDto> getSummary(Authentication auth) {
        User user = userRepository.findByMobile(auth.getName()).orElseThrow();
        return ResponseEntity.ok(rewardService.getRewardSummary(user));
    }
}
