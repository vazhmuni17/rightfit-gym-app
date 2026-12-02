package com.rightfit.rightfit_gym.dto.challenge;

import com.rightfit.rightfit_gym.entity.enums.ChallengeStatus;
import lombok.Data;
import java.time.LocalDateTime;

@Data
public class UserChallengeDto {
    private Long id;
    private ChallengeDto challenge;
    private Integer currentValue;
    private ChallengeStatus status;
    private LocalDateTime joinedAt;
    private LocalDateTime completedAt;
    private Double progress; // calculated: currentValue / targetValue
}
