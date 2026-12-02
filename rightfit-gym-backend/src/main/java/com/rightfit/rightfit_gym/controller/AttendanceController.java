package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.service.AttendanceService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/attendance")
public class AttendanceController {
    private final AttendanceService service;
    public AttendanceController(AttendanceService service){this.service=service;}

    @PostMapping("/check-in")
    public ResponseEntity<?> checkIn(Authentication auth){return ResponseEntity.ok(service.checkIn(auth.getName()));}

    @GetMapping("/my")
    public ResponseEntity<?> my(Authentication auth){return ResponseEntity.ok(service.myAttendance(auth.getName()));}

    @GetMapping("/all")
    public ResponseEntity<?> all(){return ResponseEntity.ok(service.allAttendance());}
}
