package com.rightfit.rightfit_gym.dto;

public class ProfileUpdateRequest {
    private String fullName;
    private String email;
    private String mobile;
    private String password;
    private String profileImageUrl;
    private String adminLabel;
    private Double height;
    private Double weight;
    private String fitnessGoal;

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getMobile() { return mobile; }
    public void setMobile(String mobile) { this.mobile = mobile; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getProfileImageUrl() { return profileImageUrl; }
    public void setProfileImageUrl(String profileImageUrl) { this.profileImageUrl = profileImageUrl; }
    public String getAdminLabel() { return adminLabel; }
    public void setAdminLabel(String adminLabel) { this.adminLabel = adminLabel; }
    public Double getHeight() { return height; }
    public void setHeight(Double height) { this.height = height; }
    public Double getWeight() { return weight; }
    public void setWeight(Double weight) { this.weight = weight; }
    public String getFitnessGoal() { return fitnessGoal; }
    public void setFitnessGoal(String fitnessGoal) { this.fitnessGoal = fitnessGoal; }
}
