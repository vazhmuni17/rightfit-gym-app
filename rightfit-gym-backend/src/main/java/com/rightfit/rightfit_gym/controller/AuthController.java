package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.*;
import com.rightfit.rightfit_gym.service.AuthService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final AuthService authService;
    public AuthController(AuthService authService){this.authService=authService;}

    @PostMapping("/register")
    public ResponseEntity<?> register(@Valid @RequestBody RegisterRequest request){
        try { return ResponseEntity.ok(authService.register(request)); }
        catch(RuntimeException ex){ return ResponseEntity.badRequest().body(new ApiResponse(false, ex.getMessage())); }
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@Valid @RequestBody LoginRequest request){
        try { return ResponseEntity.ok(authService.login(request)); }
        catch(RuntimeException ex){ return ResponseEntity.badRequest().body(new ApiResponse(false, ex.getMessage())); }
    }

    /** Step 1: User enters email → OTP is generated and emailed */
    @PostMapping("/forgot-password")
    public ResponseEntity<?> forgotPassword(@RequestBody Map<String, String> body){
        try {
            String email = body.get("email");
            if (email == null || email.isBlank()) {
                return ResponseEntity.badRequest().body(new ApiResponse(false, "Email is required"));
            }
            authService.sendOtp(email.trim().toLowerCase());
            return ResponseEntity.ok(new ApiResponse(true, "OTP sent to " + email));
        } catch (RuntimeException ex) {
            return ResponseEntity.badRequest().body(new ApiResponse(false, ex.getMessage()));
        }
    }

    /** Step 2: User enters OTP + new password → password is reset */
    @PostMapping("/reset-password")
    public ResponseEntity<?> resetPassword(@RequestBody Map<String, String> body){
        try {
            String email = body.get("email");
            String otp = body.get("otp");
            String newPassword = body.get("newPassword");
            if (email == null || otp == null || newPassword == null) {
                return ResponseEntity.badRequest().body(new ApiResponse(false, "email, otp and newPassword are required"));
            }
            if (newPassword.length() < 6) {
                return ResponseEntity.badRequest().body(new ApiResponse(false, "Password must be at least 6 characters"));
            }
            authService.resetPassword(email.trim().toLowerCase(), otp.trim(), newPassword);
            return ResponseEntity.ok(new ApiResponse(true, "Password reset successful. Please login with your new password."));
        } catch (RuntimeException ex) {
            return ResponseEntity.badRequest().body(new ApiResponse(false, ex.getMessage()));
        }
    }
}
