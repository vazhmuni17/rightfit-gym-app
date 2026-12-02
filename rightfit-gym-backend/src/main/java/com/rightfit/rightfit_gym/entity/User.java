package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "users")
public class User {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name="full_name", nullable=false)
    private String fullName;

    @Column(unique=true, nullable=false)
    private String mobile;

    @Column(unique=true)
    private String email;

    @Column(nullable=false)
    private String password;

    @Column(nullable=false)
    private String role = "CUSTOMER"; // ADMIN or CUSTOMER

    private String adminLabel = "Super Admin";
    private String gender;
    private Integer age;
    private Double height;
    private Double weight;
    private Double targetWeight;
    private String injuryHistory;
    private String fitnessGoal;
    private String profileImageUrl;
    private String faceReferenceUrl;
    private LocalDateTime createdAt = LocalDateTime.now();

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public String getFullName(){return fullName;} public void setFullName(String fullName){this.fullName=fullName;}
    public String getMobile(){return mobile;} public void setMobile(String mobile){this.mobile=mobile;}
    public String getEmail(){return email;} public void setEmail(String email){this.email=email;}
    public String getPassword(){return password;} public void setPassword(String password){this.password=password;}
    public String getRole(){return role;} public void setRole(String role){this.role=role;}
    public String getAdminLabel(){return adminLabel;} public void setAdminLabel(String adminLabel){this.adminLabel=adminLabel;}
    public String getGender(){return gender;} public void setGender(String gender){this.gender=gender;}
    public Integer getAge(){return age;} public void setAge(Integer age){this.age=age;}
    public Double getHeight(){return height;} public void setHeight(Double height){this.height=height;}
    public Double getWeight(){return weight;} public void setWeight(Double weight){this.weight=weight;}
    public Double getTargetWeight(){return targetWeight;} public void setTargetWeight(Double targetWeight){this.targetWeight=targetWeight;}
    public String getInjuryHistory(){return injuryHistory;} public void setInjuryHistory(String injuryHistory){this.injuryHistory=injuryHistory;}
    public String getFitnessGoal(){return fitnessGoal;} public void setFitnessGoal(String fitnessGoal){this.fitnessGoal=fitnessGoal;}
    public String getProfileImageUrl(){return profileImageUrl;} public void setProfileImageUrl(String profileImageUrl){this.profileImageUrl=profileImageUrl;}
    public String getFaceReferenceUrl(){return faceReferenceUrl;} public void setFaceReferenceUrl(String faceReferenceUrl){this.faceReferenceUrl=faceReferenceUrl;}
    public LocalDateTime getCreatedAt(){return createdAt;} public void setCreatedAt(LocalDateTime createdAt){this.createdAt=createdAt;}
}
