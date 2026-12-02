package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "gym_config")
public class GymConfig {
    @Id
    private Long id = 1L; // Always 1 for global config

    private String gymName = "RightFit Gym";
    private String logoUrl;
    private String splashImageUrl;
    private String onboardingImageUrl;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getGymName() { return gymName; }
    public void setGymName(String gymName) { this.gymName = gymName; }
    public String getLogoUrl() { return logoUrl; }
    public void setLogoUrl(String logoUrl) { this.logoUrl = logoUrl; }
    public String getSplashImageUrl() { return splashImageUrl; }
    public void setSplashImageUrl(String splashImageUrl) { this.splashImageUrl = splashImageUrl; }
    public String getOnboardingImageUrl() { return onboardingImageUrl; }
    public void setOnboardingImageUrl(String onboardingImageUrl) { this.onboardingImageUrl = onboardingImageUrl; }
}
