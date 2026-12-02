package com.rightfit.rightfit_gym.entity;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.time.LocalTime;

@Entity
@Table(name="attendance")
public class Attendance {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    private Long id;

    @ManyToOne private User user;

    private LocalDate attendanceDate;
    private LocalTime checkInTime;
    private String status = "PRESENT";

    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public User getUser(){return user;} public void setUser(User user){this.user=user;}
    public LocalDate getAttendanceDate(){return attendanceDate;} public void setAttendanceDate(LocalDate attendanceDate){this.attendanceDate=attendanceDate;}
    public LocalTime getCheckInTime(){return checkInTime;} public void setCheckInTime(LocalTime checkInTime){this.checkInTime=checkInTime;}
    public String getStatus(){return status;} public void setStatus(String status){this.status=status;}
}
