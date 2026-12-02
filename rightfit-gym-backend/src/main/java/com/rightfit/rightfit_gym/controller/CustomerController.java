package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.service.CustomerService;
import com.rightfit.rightfit_gym.service.FileStorageService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/customer")
public class CustomerController {
    private final CustomerService customerService;
    private final FileStorageService fileStorageService;

    public CustomerController(CustomerService customerService, FileStorageService fileStorageService){
        this.customerService=customerService;
        this.fileStorageService = fileStorageService;
    }

    @GetMapping("/profile")
    public ResponseEntity<?> profile(Authentication authentication){
        return ResponseEntity.ok(customerService.getProfile(authentication.getName()));
    }

    @GetMapping("/dashboard")
    public ResponseEntity<?> dashboard(Authentication authentication){
        return ResponseEntity.ok(customerService.dashboard(authentication.getName()));
    }

    @PutMapping("/profile")
    public ResponseEntity<?> updateProfile(Authentication authentication, @RequestBody com.rightfit.rightfit_gym.dto.ProfileUpdateRequest request) {
        try {
            com.rightfit.rightfit_gym.entity.User user = customerService.updateProfile(authentication.getName(), request);
            return ResponseEntity.ok(customerService.getProfile(user.getMobile())); 
        } catch (RuntimeException ex) {
            return ResponseEntity.badRequest().body(new com.rightfit.rightfit_gym.dto.ApiResponse(false, ex.getMessage()));
        }
    }

    @PostMapping("/profile/image")
    public ResponseEntity<?> uploadProfileImage(Authentication authentication, @RequestParam("image") MultipartFile file) {
        try {
            String fileName = fileStorageService.storeProfileImage(file);
            com.rightfit.rightfit_gym.dto.ProfileUpdateRequest request = new com.rightfit.rightfit_gym.dto.ProfileUpdateRequest();
            request.setProfileImageUrl("/uploads/profiles/" + fileName);
            customerService.updateProfile(authentication.getName(), request);
            return ResponseEntity.ok(new com.rightfit.rightfit_gym.dto.ApiResponse(true, "Image uploaded successfully"));
        } catch (Exception e) {
            return ResponseEntity.internalServerError().body(new com.rightfit.rightfit_gym.dto.ApiResponse(false, e.getMessage()));
        }
    }
}
