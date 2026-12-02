package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.PaymentRequest;
import com.rightfit.rightfit_gym.service.PaymentService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/payments")
public class PaymentController {
    private final PaymentService service;
    public PaymentController(PaymentService service){this.service=service;}

    @PostMapping("/pay")
    public ResponseEntity<?> pay(Authentication auth, @RequestBody PaymentRequest request){return ResponseEntity.ok(service.pay(auth.getName(), request));}

    @GetMapping("/my")
    public ResponseEntity<?> my(Authentication auth){return ResponseEntity.ok(service.myPayments(auth.getName()));}

    @GetMapping("/all")
    public ResponseEntity<?> all(){return ResponseEntity.ok(service.allPayments());}
}
