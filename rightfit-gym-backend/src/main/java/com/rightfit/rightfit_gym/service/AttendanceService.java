package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.repository.*;
import org.springframework.stereotype.Service;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

@Service
public class AttendanceService {
    private final AttendanceRepository attendanceRepo;
    private final UserRepository userRepo;

    public AttendanceService(AttendanceRepository attendanceRepo, UserRepository userRepo){
        this.attendanceRepo=attendanceRepo; this.userRepo=userRepo;
    }

    public Attendance checkIn(String mobile){
        User user=userRepo.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
        java.util.Optional<Attendance> existing = attendanceRepo.findByUserId(user.getId())
            .stream().filter(a -> a.getAttendanceDate().isEqual(LocalDate.now())).findFirst();
        if (existing.isPresent()) return existing.get(); // already checked in — return existing record
        Attendance attendance=new Attendance();
        attendance.setUser(user);
        attendance.setAttendanceDate(LocalDate.now());
        attendance.setCheckInTime(LocalTime.now());
        attendance.setStatus("PRESENT");
        return attendanceRepo.save(attendance);
    }

    public List<Attendance> myAttendance(String mobile){
        User user=userRepo.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
        return attendanceRepo.findByUserId(user.getId());
    }

    public List<Attendance> allAttendance(){return attendanceRepo.findAll();}
}
