package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name="payments")
public class Payment {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;

    @ManyToOne private User user;
    @ManyToOne private MembershipPlan plan;

    private Double amount;
    private String method;
    private String transactionId;
    private String status = "SUCCESS";
    private LocalDateTime paidAt = LocalDateTime.now();

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public User getUser(){return user;} public void setUser(User user){this.user=user;}
    public MembershipPlan getPlan(){return plan;} public void setPlan(MembershipPlan plan){this.plan=plan;}
    public Double getAmount(){return amount;} public void setAmount(Double amount){this.amount=amount;}
    public String getMethod(){return method;} public void setMethod(String method){this.method=method;}
    public String getTransactionId(){return transactionId;} public void setTransactionId(String transactionId){this.transactionId=transactionId;}
    public String getStatus(){return status;} public void setStatus(String status){this.status=status;}
    public LocalDateTime getPaidAt(){return paidAt;} public void setPaidAt(LocalDateTime paidAt){this.paidAt=paidAt;}
}
