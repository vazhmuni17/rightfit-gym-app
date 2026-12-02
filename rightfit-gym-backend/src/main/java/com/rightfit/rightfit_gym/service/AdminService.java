package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.repository.*;
import com.rightfit.rightfit_gym.entity.Report;
import com.rightfit.rightfit_gym.entity.User;
import com.rightfit.rightfit_gym.entity.UserMembership;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import java.time.format.DateTimeFormatter;

@Service
public class AdminService {
    private final UserRepository userRepo;
    private final MembershipPlanRepository planRepo;
    private final AttendanceRepository attendanceRepo;
    private final PaymentRepository paymentRepo;
    private final ReportRepository reportRepo;
    private final UserMembershipRepository userMembershipRepo;

    public AdminService(UserRepository userRepo, MembershipPlanRepository planRepo, AttendanceRepository attendanceRepo, PaymentRepository paymentRepo, ReportRepository reportRepo, UserMembershipRepository userMembershipRepo){
        this.userRepo=userRepo; this.planRepo=planRepo; this.attendanceRepo=attendanceRepo; this.paymentRepo=paymentRepo; this.reportRepo=reportRepo; this.userMembershipRepo = userMembershipRepo;
    }

    public Map<String,Object> dashboard(){
        double revenue = paymentRepo.findAll().stream().mapToDouble(p -> p.getAmount()==null ? 0 : p.getAmount()).sum();
        long customerCount = userRepo.countByRole("CUSTOMER");
        
        long attendanceCount = attendanceRepo.countUniqueUsersByAttendanceDate(LocalDate.now());
        
        int ratePercent = customerCount > 0 ? (int)((attendanceCount * 100.0) / customerCount) : 0;
        if (ratePercent > 100) ratePercent = 100;

        String attendanceRate = ratePercent + "%";
        double attendanceProgress = (double)ratePercent / 100.0;

        Map<String, Object> data = new HashMap<>();
        data.put("totalMembers", customerCount);
        data.put("membershipPlans", planRepo.count());
        data.put("attendanceCount", attendanceCount);
        data.put("monthlyRevenue", revenue);
        data.put("attendanceRate", attendanceRate);
        data.put("attendanceProgress", attendanceProgress);
        
        // Membership Distribution Data
        List<UserMembership> memberships = userMembershipRepo.findAll();
        Map<String, Long> distribution = memberships.stream()
            .collect(Collectors.groupingBy(m -> m.getPlan().getName(), Collectors.counting()));
        data.put("membershipDistribution", distribution);

        data.put("recentMembers", userRepo.findByRole("CUSTOMER").stream()
            .sorted((u1, u2) -> u2.getCreatedAt().compareTo(u1.getCreatedAt()))
            .limit(5)
            .map(u -> Map.of(
                "id", u.getId(),
                "fullName", u.getFullName(),
                "createdAt", u.getCreatedAt().toString()
            )).collect(Collectors.toList()));
        
        data.put("recentPayments", paymentRepo.findTop5ByOrderByPaidAtDesc().stream().map(p -> Map.of(
            "id", p.getId(),
            "planName", p.getPlan() != null ? p.getPlan().getName() : "N/A",
            "amount", p.getAmount() != null ? p.getAmount() : 0,
            "status", p.getStatus() != null ? p.getStatus() : "SUCCESS",
            "paidAt", p.getPaidAt().toString()
        )).collect(Collectors.toList()));

        return data;
    }

    public List<Map<String, Object>> getReports() {
        DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("dd MMM yyyy");
        DateTimeFormatter timeFormatter = DateTimeFormatter.ofPattern("hh:mm a");
        
        return reportRepo.findAllByOrderByGeneratedAtDesc().stream().map(r -> {
            Map<String, Object> map = new HashMap<>();
            map.put("id", r.getId());
            map.put("name", r.getName());
            map.put("desc", r.getDescription());
            map.put("status", r.getStatus());
            map.put("type", r.getType());
            map.put("date", r.getGeneratedAt().format(dateFormatter));
            map.put("time", r.getGeneratedAt().format(timeFormatter));
            return map;
        }).collect(Collectors.toList());
    }

    public Report saveReport(Report report) {
        if (report.getStatus() == null) report.setStatus("Completed");
        return reportRepo.save(report);
    }

    @Transactional
    public void deleteReport(Long id) {
        reportRepo.deleteById(id);
    }

    public List<Map<String, Object>> getSupportChats() {
        return List.of(
            Map.of("id", 1, "name", "Rohit Sharma", "status", "Pending", "message", "How to freeze plan?"),
            Map.of("id", 2, "name", "Anjali Verma", "status", "Active", "message", "Query about trainer"),
            Map.of("id", 3, "name", "Vikram Singh", "status", "Closed", "message", "Payment error"),
            Map.of("id", 4, "name", "Neha Patel", "status", "Active", "message", "Diet plan update")
        );
    }
}
