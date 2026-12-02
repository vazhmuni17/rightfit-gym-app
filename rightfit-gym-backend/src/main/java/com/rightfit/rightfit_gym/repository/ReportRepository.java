package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.Report;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface ReportRepository extends JpaRepository<Report, Long> {
    List<Report> findAllByOrderByGeneratedAtDesc();
}
