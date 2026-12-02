package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;
import java.util.List;
import com.fasterxml.jackson.annotation.JsonIgnore;

@Entity
@Table(name="membership_plans")
public class MembershipPlan {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;
    private String name;
    private String duration;
    private Double price;
    @Column(length=1000)
    private String benefits;
    private Boolean active = true;

    @OneToMany(mappedBy = "plan", cascade = CascadeType.ALL, orphanRemoval = true)
    @JsonIgnore
    private List<UserMembership> userMemberships;

    @OneToMany(mappedBy = "plan", cascade = CascadeType.ALL, orphanRemoval = true)
    @JsonIgnore
    private List<Payment> payments;

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public String getName(){return name;} public void setName(String name){this.name=name;}
    public String getDuration(){return duration;} public void setDuration(String duration){this.duration=duration;}
    public Double getPrice(){return price;} public void setPrice(Double price){this.price=price;}
    public String getBenefits(){return benefits;} public void setBenefits(String benefits){this.benefits=benefits;}
    public Boolean getActive(){return active;} public void setActive(Boolean active){this.active=active;}
    
    public List<UserMembership> getUserMemberships() { return userMemberships; }
    public void setUserMemberships(List<UserMembership> userMemberships) { this.userMemberships = userMemberships; }
    public List<Payment> getPayments() { return payments; }
    public void setPayments(List<Payment> payments) { this.payments = payments; }
}
