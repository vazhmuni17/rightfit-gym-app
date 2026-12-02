package com.rightfit.rightfit_gym.dto;

import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.entity.UserMembership;
import java.time.format.DateTimeFormatter;

public class ProfileResponse {
    private Long id; private String fullName; private String mobile; private String email; private String role;
    private String adminLabel;
    private String gender; private Integer age; private Double height; private Double weight; private String fitnessGoal; private String profileImageUrl;
    private String membership;
    private String expiryDate;

    public ProfileResponse(User user, UserMembership activeMembership){
        id=user.getId(); fullName=user.getFullName(); mobile=user.getMobile(); email=user.getEmail(); role=user.getRole();
        adminLabel=user.getAdminLabel();
        gender=user.getGender(); age=user.getAge(); height=user.getHeight(); weight=user.getWeight(); fitnessGoal=user.getFitnessGoal(); profileImageUrl=user.getProfileImageUrl();
        
        if (activeMembership != null) {
            membership = activeMembership.getPlan().getName();
            expiryDate = activeMembership.getEndDate().format(DateTimeFormatter.ofPattern("dd MMM yyyy"));
        } else {
            membership = "No Plan";
            expiryDate = "N/A";
        }
    }
    public Long getId(){return id;} public String getFullName(){return fullName;} public String getMobile(){return mobile;}
    public String getEmail(){return email;} public String getRole(){return role;}
    public String getAdminLabel(){return adminLabel;}
    public String getGender(){return gender;}
    public Integer getAge(){return age;} public Double getHeight(){return height;} public Double getWeight(){return weight;}
    public String getFitnessGoal(){return fitnessGoal;} public String getProfileImageUrl(){return profileImageUrl;}
    public String getMembership(){return membership;}
    public String getExpiryDate(){return expiryDate;}
}
