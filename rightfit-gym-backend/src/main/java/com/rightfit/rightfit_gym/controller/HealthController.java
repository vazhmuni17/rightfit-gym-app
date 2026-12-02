package com.rightfit.rightfit_gym.controller;

import org.springframework.web.bind.annotation.*;

@RestController
public class HealthController {
    @GetMapping("/")
    public String home(){return "RightFit Gym Backend Running on port 8081";}
    @GetMapping("/api/health")
    public String health(){return "OK";}
}
