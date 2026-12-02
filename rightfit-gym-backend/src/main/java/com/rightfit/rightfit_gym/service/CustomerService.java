package com.rightfit.rightfit_gym.service;

import com.rightfit.rightfit_gym.dto.ProfileResponse;
import com.rightfit.rightfit_gym.entity.*;
import com.rightfit.rightfit_gym.repository.*;
import org.springframework.stereotype.Service;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class CustomerService {
    private final UserRepository userRepository;
    private final NotificationRepository notificationRepository;
    private final UserMembershipRepository userMembershipRepository;
    private final AttendanceRepository attendanceRepository;
    private final WorkoutPlanRepository workoutPlanRepository;
    private final DietPlanRepository dietPlanRepository;
    private final ProgressRepository progressRepository;

    public CustomerService(UserRepository userRepository, 
                           NotificationRepository notificationRepository,
                           UserMembershipRepository userMembershipRepository,
                           AttendanceRepository attendanceRepository,
                           WorkoutPlanRepository workoutPlanRepository,
                           DietPlanRepository dietPlanRepository,
                           ProgressRepository progressRepository){
        this.userRepository=userRepository;
        this.notificationRepository = notificationRepository;
        this.userMembershipRepository = userMembershipRepository;
        this.attendanceRepository = attendanceRepository;
        this.workoutPlanRepository = workoutPlanRepository;
        this.dietPlanRepository = dietPlanRepository;
        this.progressRepository = progressRepository;
    }

    public User getUserByMobile(String mobile){
        return userRepository.findByMobile(mobile).orElseThrow(()->new RuntimeException("User not found"));
    }

    public ProfileResponse getProfile(String mobile){ 
        User user = getUserByMobile(mobile);
        UserMembership activeMembership = userMembershipRepository.findByUserId(user.getId())
            .stream().filter(m -> "ACTIVE".equals(m.getStatus())).findFirst().orElse(null);
        return new ProfileResponse(user, activeMembership); 
    }

    public User updateProfile(String mobile, com.rightfit.rightfit_gym.dto.ProfileUpdateRequest request) {
        User user = getUserByMobile(mobile);
        if (request.getFullName() != null) user.setFullName(request.getFullName());
        if (request.getEmail() != null) user.setEmail(request.getEmail());
        if (request.getProfileImageUrl() != null) user.setProfileImageUrl(request.getProfileImageUrl());
        if (request.getHeight() != null) user.setHeight(request.getHeight());
        if (request.getWeight() != null) user.setWeight(request.getWeight());
        if (request.getFitnessGoal() != null) user.setFitnessGoal(request.getFitnessGoal());

        if (request.getMobile() != null && !request.getMobile().equals(user.getMobile())) {
            if (userRepository.existsByMobile(request.getMobile())) throw new RuntimeException("Mobile number already in use");
            user.setMobile(request.getMobile());
        }
        return userRepository.save(user);
    }

    public Map<String,Object> dashboard(String mobile){
        User user=getUserByMobile(mobile);
        LocalDate today = LocalDate.now();
        
        // 1. Unread Notifications Count
        long unreadCount = notificationRepository.countByUserIdAndReadStatusFalse(user.getId());
        
        // 2. Membership Info
        Optional<UserMembership> activeMembership = userMembershipRepository.findByUserId(user.getId())
            .stream().filter(m -> "ACTIVE".equals(m.getStatus())).findFirst();

        // 3. Today's Attendance
        Optional<Attendance> todayAttendance = attendanceRepository.findByUserId(user.getId())
            .stream().filter(a -> a.getAttendanceDate().isEqual(today)).findFirst();

        // 4. Workout Plan (Real DB data)
        List<WorkoutPlan> workoutPlans = workoutPlanRepository.findAll();
        String todayWorkout = workoutPlans.isEmpty() ? "Rest Day" : workoutPlans.get(0).getTitle();

        // 5. Diet Plan & Progress (Real DB data)
        List<DietPlan> dietPlans = dietPlanRepository.findAll();
        int targetCals = dietPlans.isEmpty() ? 2000 : dietPlans.get(0).getTargetCalories();
        
        List<Progress> todayProgress = progressRepository.findByUserIdAndProgressDate(user.getId(), today);
        int consumedCals = todayProgress.stream().mapToInt(p -> p.getCaloriesConsumed() != null ? p.getCaloriesConsumed() : 0).sum();
        double waterLiters = todayProgress.stream().mapToDouble(p -> p.getWaterLiters() != null ? p.getWaterLiters() : 0.0).sum();

        // 6. Reminders (Real DB data from Notifications)
        List<String> reminders = notificationRepository.findAll().stream()
            .filter(n -> n.getUser().getId().equals(user.getId()))
            .limit(3)
            .map(Notification::getMessage)
            .collect(Collectors.toList());
        
        if (reminders.isEmpty()) {
            reminders = List.of("Drink Water", "Workout Reminder", "Log your meals");
        }

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd MMM yyyy");

        Map<String, Object> data = new HashMap<>();
        data.put("fullName", user.getFullName());
        data.put("membership", activeMembership.isPresent() ? activeMembership.get().getPlan().getName() : "No Plan");
        data.put("expiryDate", activeMembership.isPresent() ? activeMembership.get().getEndDate().format(formatter) : "N/A");
        data.put("checkIn", todayAttendance.isPresent() ? "Done" : "Not Done");
        data.put("workout", todayWorkout);
        data.put("calories", consumedCals + " / " + targetCals);
        data.put("water", waterLiters + " / 3L");
        data.put("reminders", reminders);
        data.put("unreadCount", unreadCount);

        return data;
    }
}
