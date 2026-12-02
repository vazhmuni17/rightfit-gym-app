package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.dto.*;
import com.rightfit.rightfit_gym.entity.OtpCode;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.repository.OtpRepository;
import com.rightfit.rightfit_gym.repository.UserRepository;
import com.rightfit.rightfit_gym.security.JwtUtil;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.security.SecureRandom;
import java.time.LocalDateTime;

@Service
public class AuthService {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;
    private final OtpRepository otpRepository;
    private final JavaMailSender mailSender;

    public AuthService(UserRepository userRepository,
                       PasswordEncoder passwordEncoder,
                       JwtUtil jwtUtil,
                       OtpRepository otpRepository,
                       JavaMailSender mailSender) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtUtil = jwtUtil;
        this.otpRepository = otpRepository;
        this.mailSender = mailSender;
    }

    public AuthResponse register(RegisterRequest request){
        if(userRepository.existsByMobile(request.getMobile())) throw new RuntimeException("Mobile number already registered");
        if(request.getEmail()!=null && !request.getEmail().isBlank() && userRepository.existsByEmail(request.getEmail())) throw new RuntimeException("Email already registered");
        User user=new User();
        user.setFullName(request.getFullName()); user.setMobile(request.getMobile()); user.setEmail(request.getEmail());
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        user.setRole(request.getRole()==null ? "CUSTOMER" : request.getRole().toUpperCase());
        user.setGender(request.getGender());
        user.setAge(request.getAge());
        user.setHeight(request.getHeight());
        user.setWeight(request.getWeight());
        user.setFitnessGoal(request.getFitnessGoal());
        user.setProfileImageUrl(request.getProfileImageUrl());
        User saved=userRepository.save(user);
        return new AuthResponse(jwtUtil.generateToken(saved.getMobile(), saved.getRole()), saved.getId(), saved.getFullName(), saved.getMobile(), saved.getRole());
    }

    public AuthResponse login(LoginRequest request){
        User user=userRepository.findByMobile(request.getMobile()).orElseThrow(()->new RuntimeException("Invalid mobile number or password"));
        if(!passwordEncoder.matches(request.getPassword(), user.getPassword())) throw new RuntimeException("Invalid mobile number or password");
        return new AuthResponse(jwtUtil.generateToken(user.getMobile(), user.getRole()), user.getId(), user.getFullName(), user.getMobile(), user.getRole());
    }

    public User updateProfile(String mobile, ProfileUpdateRequest request) {
        User user = userRepository.findByMobile(mobile).orElseThrow(() -> new RuntimeException("User not found"));
        if (request.getFullName() != null) user.setFullName(request.getFullName());
        if (request.getEmail() != null) user.setEmail(request.getEmail());
        if (request.getAdminLabel() != null) user.setAdminLabel(request.getAdminLabel());
        if (request.getMobile() != null && !request.getMobile().equals(user.getMobile())) {
            if (userRepository.existsByMobile(request.getMobile())) throw new RuntimeException("Mobile number already in use");
            user.setMobile(request.getMobile());
        }
        if (request.getProfileImageUrl() != null) user.setProfileImageUrl(request.getProfileImageUrl());
        if (request.getPassword() != null && !request.getPassword().isBlank()) {
            user.setPassword(passwordEncoder.encode(request.getPassword()));
        }
        return userRepository.save(user);
    }

    // ── Forgot Password ─────────────────────────────────────────────────────────

    /** Generate a 6-digit OTP, save it, and email it to the user. */
    public void sendOtp(String email) {
        // Check if the email belongs to a registered user
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("No account found with this email address"));

        // Generate a 6-digit OTP
        String otp = String.format("%06d", new SecureRandom().nextInt(999999));

        // Save OTP (expires in 10 minutes)
        OtpCode otpCode = new OtpCode(email, otp, LocalDateTime.now().plusMinutes(10));
        otpRepository.save(otpCode);

        // Send OTP email
        SimpleMailMessage message = new SimpleMailMessage();
        message.setTo(email);
        message.setSubject("RightFit Gym — Password Reset OTP");
        message.setText(
            "Hello " + user.getFullName() + ",\n\n" +
            "Your OTP for password reset is:\n\n" +
            "   " + otp + "\n\n" +
            "This OTP is valid for 10 minutes. Do not share it with anyone.\n\n" +
            "If you did not request this, please ignore this email.\n\n" +
            "— RightFit Gym Team"
        );
        mailSender.send(message);
    }

    /** Verify OTP and reset the password. */
    public void resetPassword(String email, String otp, String newPassword) {
        OtpCode otpCode = otpRepository.findLatestValid(email)
                .orElseThrow(() -> new RuntimeException("No valid OTP found. Please request a new OTP."));

        if (LocalDateTime.now().isAfter(otpCode.getExpiresAt())) {
            throw new RuntimeException("OTP has expired. Please request a new OTP.");
        }

        if (!otpCode.getCode().equals(otp)) {
            throw new RuntimeException("Invalid OTP. Please try again.");
        }

        // Mark OTP as used
        otpCode.setUsed(true);
        otpRepository.save(otpCode);

        // Update password
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);

        // Clean up all OTPs for this email
        otpRepository.deleteAllByEmail(email);
    }
}
