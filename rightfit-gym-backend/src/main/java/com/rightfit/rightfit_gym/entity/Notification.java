package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name="notifications")
public class Notification {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;

    @ManyToOne private User user;

    private String title;
    @Column(length=1000)
    private String message;
    private String type;
    private Boolean readStatus = false;
    private LocalDateTime createdAt = LocalDateTime.now();

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public User getUser(){return user;} public void setUser(User user){this.user=user;}
    public String getTitle(){return title;} public void setTitle(String title){this.title=title;}
    public String getMessage(){return message;} public void setMessage(String message){this.message=message;}
    public String getType(){return type;} public void setType(String type){this.type=type;}
    public Boolean getReadStatus(){return readStatus;} public void setReadStatus(Boolean readStatus){this.readStatus=readStatus;}
    public LocalDateTime getCreatedAt(){return createdAt;} public void setCreatedAt(LocalDateTime createdAt){this.createdAt=createdAt;}
}
