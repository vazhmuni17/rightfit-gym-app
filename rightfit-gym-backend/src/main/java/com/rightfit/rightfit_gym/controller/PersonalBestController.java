package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.challenge.PersonalBestDto;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.repository.UserRepository;
import com.rightfit.rightfit_gym.service.PersonalBestService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/personal-bests")
@RequiredArgsConstructor
public class PersonalBestController {
    private final PersonalBestService personalBestService;
    private final UserRepository userRepository;

    @GetMapping
    public ResponseEntity<List<PersonalBestDto>> getMyBests(Authentication auth) {
        User user = userRepository.findByMobile(auth.getName()).orElseThrow();
        return ResponseEntity.ok(personalBestService.getMyBests(user));
    }

    @PostMapping
    public ResponseEntity<PersonalBestDto> updateBest(@RequestParam String activity, @RequestParam Double value, @RequestParam String unit, Authentication auth) {
        User user = userRepository.findByMobile(auth.getName()).orElseThrow();
        return ResponseEntity.ok(personalBestService.updateBest(user, activity, value, unit));
    }
}
