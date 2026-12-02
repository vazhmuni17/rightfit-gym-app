package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name="user_memberships")
public class UserMembership {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;

    @ManyToOne private User user;
    @ManyToOne private MembershipPlan plan;

    private LocalDate startDate;
    private LocalDate endDate;
    private String status = "ACTIVE";

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public User getUser(){return user;} public void setUser(User user){this.user=user;}
    public MembershipPlan getPlan(){return plan;} public void setPlan(MembershipPlan plan){this.plan=plan;}
    public LocalDate getStartDate(){return startDate;} public void setStartDate(LocalDate startDate){this.startDate=startDate;}
    public LocalDate getEndDate(){return endDate;} public void setEndDate(LocalDate endDate){this.endDate=endDate;}
    public String getStatus(){return status;} public void setStatus(String status){this.status=status;}
}
