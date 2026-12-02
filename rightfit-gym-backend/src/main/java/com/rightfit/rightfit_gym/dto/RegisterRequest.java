package com.rightfit.rightfit_gym.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class RegisterRequest {
    @NotBlank private String fullName;
    @NotBlank private String mobile;
    private String email;
    @NotBlank @Size(min=6) private String password;
    private String role = "CUSTOMER";
    
    private String gender;
    private Integer age;
    private Double height;
    private Double weight;
    private String fitnessGoal;
    private String profileImageUrl;

    public String getFullName(){return fullName;} public void setFullName(String fullName){this.fullName=fullName;}
    public String getMobile(){return mobile;} public void setMobile(String mobile){this.mobile=mobile;}
    public String getEmail(){return email;} public void setEmail(String email){this.email=email;}
    public String getPassword(){return password;} public void setPassword(String password){this.password=password;}
    public String getRole(){return role;} public void setRole(String role){this.role=role;}
    
    public String getGender(){return gender;} public void setGender(String gender){this.gender=gender;}
    public Integer getAge(){return age;} public void setAge(Integer age){this.age=age;}
    public Double getHeight(){return height;} public void setHeight(Double height){this.height=height;}
    public Double getWeight(){return weight;} public void setWeight(Double weight){this.weight=weight;}
    public String getFitnessGoal(){return fitnessGoal;} public void setFitnessGoal(String fitnessGoal){this.fitnessGoal=fitnessGoal;}
    public String getProfileImageUrl(){return profileImageUrl;} public void setProfileImageUrl(String profileImageUrl){this.profileImageUrl=profileImageUrl;}
}
