package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.service.InjuryRiskService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.security.Principal;
import com.rightfit.rightfit_gym.repository.UserRepository;
import com.rightfit.rightfit_gym.entity.User;
import java.util.Map;

@RestController
@RequestMapping("/api/ai/injury-risk")
public class InjuryRiskController {

    private final InjuryRiskService injuryRiskService;
    private final UserRepository userRepository;

    public InjuryRiskController(InjuryRiskService injuryRiskService, UserRepository userRepository) {
        this.injuryRiskService = injuryRiskService;
        this.userRepository = userRepository;
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> assessInjuryRisk(Principal principal) {
        User user = userRepository.findByMobile(principal.getName()).orElseThrow();
        return ResponseEntity.ok(injuryRiskService.predictInjuryRisk(user.getId()));
    }
}
