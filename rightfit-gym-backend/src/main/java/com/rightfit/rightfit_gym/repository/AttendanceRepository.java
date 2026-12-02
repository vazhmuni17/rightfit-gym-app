package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.Attendance;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDate;
import java.util.List;

public interface AttendanceRepository extends JpaRepository<Attendance, Long> {
    List<Attendance> findByUserId(Long userId);
    boolean existsByUserIdAndAttendanceDate(Long userId, LocalDate date);
    long countByAttendanceDate(LocalDate date);
    
    @Query("SELECT COUNT(DISTINCT a.user.id) FROM Attendance a WHERE a.attendanceDate = :date")
    long countUniqueUsersByAttendanceDate(@Param("date") LocalDate date);
}
