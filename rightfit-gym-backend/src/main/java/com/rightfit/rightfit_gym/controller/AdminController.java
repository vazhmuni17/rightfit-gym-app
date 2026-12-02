package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.ApiResponse;
import com.rightfit.rightfit_gym.dto.ProfileUpdateRequest;
import com.rightfit.rightfit_gym.entity.Report;
import com.rightfit.rightfit_gym.repository.UserRepository;
import com.rightfit.rightfit_gym.entity.GymConfig;
import com.rightfit.rightfit_gym.repository.GymConfigRepository;
import com.rightfit.rightfit_gym.service.AdminService;
import com.rightfit.rightfit_gym.service.AuthService;
import com.rightfit.rightfit_gym.service.FileStorageService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@RestController
@RequestMapping("/api/admin")
public class AdminController {
    private final AdminService adminService;
    private final UserRepository userRepository;
    private final AuthService authService;
    private final FileStorageService fileStorageService;
    private final GymConfigRepository configRepo;

    public AdminController(AdminService adminService, UserRepository userRepository, 
                           AuthService authService, FileStorageService fileStorageService,
                           GymConfigRepository configRepo)
    {
        this.adminService=adminService; 
        this.userRepository=userRepository; 
        this.authService=authService;
        this.fileStorageService = fileStorageService;
        this.configRepo = configRepo;
    }

    @GetMapping("/dashboard")
    public ResponseEntity<?> dashboard(){return ResponseEntity.ok(adminService.dashboard());}

    @GetMapping("/members")
    public ResponseEntity<?> members(){return ResponseEntity.ok(userRepository.findByRole("CUSTOMER"));}

    @GetMapping("/reports")
    public ResponseEntity<?> reports(){return ResponseEntity.ok(adminService.getReports());}

    @PostMapping("/reports")
    public ResponseEntity<?> createReport(@RequestBody Report report){
        return ResponseEntity.ok(adminService.saveReport(report));
    }

    @DeleteMapping("/reports/{id}")
    public ResponseEntity<?> deleteReport(@PathVariable Long id){
        adminService.deleteReport(id);
        return ResponseEntity.ok(new ApiResponse(true, "Report deleted"));
    }

    @GetMapping("/support-chats")
    public ResponseEntity<?> supportChats(){return ResponseEntity.ok(adminService.getSupportChats());}

    @PutMapping("/profile")
    public ResponseEntity<?> updateProfile(Authentication authentication, @RequestBody ProfileUpdateRequest request) {
        try {
            return ResponseEntity.ok(authService.updateProfile(authentication.getName(), request));
        } catch (RuntimeException ex) {
            return ResponseEntity.badRequest().body(new ApiResponse(false, ex.getMessage()));
        }
    }

    @PostMapping("/profile/image")
    public ResponseEntity<?> uploadProfileImage(Authentication authentication, @RequestParam("image") MultipartFile file) {
        try {
            String fileName = fileStorageService.storeProfileImage(file);
            ProfileUpdateRequest request = new ProfileUpdateRequest();
            request.setProfileImageUrl("/uploads/profiles/" + fileName);
            authService.updateProfile(authentication.getName(), request);
            
            // Also update global gym config logo
            GymConfig config = configRepo.findById(1L).orElse(new GymConfig());
            config.setLogoUrl("/uploads/profiles/" + fileName);
            configRepo.save(config);
            
            return ResponseEntity.ok(new ApiResponse(true, "Logo updated successfully"));
        } catch (Exception e) {
            return ResponseEntity.internalServerError().body(new ApiResponse(false, e.getMessage()));
        }
    }

    @PostMapping("/config/splash")
    public ResponseEntity<?> uploadSplashImage(@RequestParam("image") MultipartFile file) {
        try {
            String fileName = fileStorageService.storeProfileImage(file);
            GymConfig config = configRepo.findById(1L).orElse(new GymConfig());
            config.setSplashImageUrl("/uploads/profiles/" + fileName);
            configRepo.save(config);
            return ResponseEntity.ok(new ApiResponse(true, "Splash image updated"));
        } catch (Exception e) {
            return ResponseEntity.internalServerError().body(new ApiResponse(false, e.getMessage()));
        }
    }

    @PostMapping("/config/onboarding")
    public ResponseEntity<?> uploadOnboardingImage(@RequestParam("image") MultipartFile file) {
        try {
            String fileName = fileStorageService.storeProfileImage(file);
            GymConfig config = configRepo.findById(1L).orElse(new GymConfig());
            config.setOnboardingImageUrl("/uploads/profiles/" + fileName);
            configRepo.save(config);
            return ResponseEntity.ok(new ApiResponse(true, "Onboarding image updated"));
        } catch (Exception e) {
            return ResponseEntity.internalServerError().body(new ApiResponse(false, e.getMessage()));
        }
    }

    @GetMapping("/config")
    public ResponseEntity<?> getConfig() {
        return ResponseEntity.ok(configRepo.findById(1L).orElse(new GymConfig()));
    }

    @DeleteMapping("/members/{id}")
    public ResponseEntity<?> deleteMember(@PathVariable Long id){userRepository.deleteById(id); return ResponseEntity.ok("Member deleted");}
}
