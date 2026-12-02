package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.ApiResponse;
import com.rightfit.rightfit_gym.entity.MembershipPlan;
import com.rightfit.rightfit_gym.service.MembershipService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/membership")
public class MembershipController {
    private final MembershipService service;
    public MembershipController(MembershipService service){this.service=service;}

    @GetMapping("/plans") public ResponseEntity<?> plans(){return ResponseEntity.ok(service.getPlans());}
    @PostMapping("/plans") public ResponseEntity<?> createPlan(@RequestBody MembershipPlan plan){return ResponseEntity.ok(service.savePlan(plan));}
    @PutMapping("/plans/{id}") public ResponseEntity<?> updatePlan(@PathVariable Long id, @RequestBody MembershipPlan plan){return ResponseEntity.ok(service.updatePlan(id, plan));}
    @DeleteMapping("/plans/{id}") public ResponseEntity<?> deletePlan(@PathVariable Long id){
        service.deletePlan(id); 
        return ResponseEntity.ok(new ApiResponse(true, "Membership plan deleted successfully"));
    }
    @PostMapping("/buy/{planId}") public ResponseEntity<?> buy(Authentication auth, @PathVariable Long planId){return ResponseEntity.ok(service.buyPlan(auth.getName(), planId));}
    @GetMapping("/my") public ResponseEntity<?> my(Authentication auth){return ResponseEntity.ok(service.myMemberships(auth.getName()));}
}
