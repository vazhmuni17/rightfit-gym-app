package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.service.FaceAttendanceService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.security.Principal;
import java.util.Map;

@RestController
@RequestMapping("/api/ai/face")
public class FaceAttendanceController {

    private final FaceAttendanceService faceAttendanceService;

    public FaceAttendanceController(FaceAttendanceService faceAttendanceService) {
        this.faceAttendanceService = faceAttendanceService;
    }

    @PostMapping("/register")
    public ResponseEntity<String> register(@RequestParam("image") MultipartFile file, Principal principal) {
        return ResponseEntity.ok(faceAttendanceService.registerFace(principal.getName(), file));
    }

    @PostMapping("/check-in")
    public ResponseEntity<Map<String, Object>> checkIn(@RequestParam("image") MultipartFile file, Principal principal) {
        return ResponseEntity.ok(faceAttendanceService.checkIn(principal.getName(), file));
    }
}
