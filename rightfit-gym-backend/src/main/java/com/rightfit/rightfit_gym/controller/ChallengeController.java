package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.challenge.ChallengeDto;
import com.rightfit.rightfit_gym.dto.challenge.UserChallengeDto;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.entity.enums.ChallengePeriod;
import com.rightfit.rightfit_gym.repository.UserRepository;
import com.rightfit.rightfit_gym.service.ChallengeService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/challenges")
@RequiredArgsConstructor
public class ChallengeController {
    private final ChallengeService challengeService;
    private final UserRepository userRepository;

    @GetMapping("/available")
    public ResponseEntity<List<ChallengeDto>> getAvailable(@RequestParam ChallengePeriod period) {
        return ResponseEntity.ok(challengeService.getAvailableChallenges(period));
    }

    @GetMapping("/all")
    public ResponseEntity<List<ChallengeDto>> getAll() {
        return ResponseEntity.ok(challengeService.getAllChallenges());
    }

    @PostMapping
    public ResponseEntity<ChallengeDto> create(@RequestBody com.rightfit.rightfit_gym.entity.Challenge challenge) {
        return ResponseEntity.ok(challengeService.createChallenge(challenge));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(@PathVariable Long id) {
        challengeService.deleteChallenge(id);
        return ResponseEntity.ok().build();
    }

    @GetMapping("/my")
    public ResponseEntity<List<UserChallengeDto>> getMyChallenges(Authentication auth) {
        User user = userRepository.findByMobile(auth.getName()).orElseThrow();
        return ResponseEntity.ok(challengeService.getMyChallenges(user));
    }

    @PostMapping("/{id}/join")
    public ResponseEntity<UserChallengeDto> join(@PathVariable Long id, Authentication auth) {
        User user = userRepository.findByMobile(auth.getName()).orElseThrow();
        return ResponseEntity.ok(challengeService.joinChallenge(id, user));
    }

    @PostMapping("/{id}/progress")
    public ResponseEntity<UserChallengeDto> updateProgress(@PathVariable Long id, @RequestParam Integer increment, Authentication auth) {
        User user = userRepository.findByMobile(auth.getName()).orElseThrow();
        return ResponseEntity.ok(challengeService.updateProgress(id, increment, user));
    }
}
