package com.rightfit.rightfit_gym.dto.challenge;

import com.rightfit.rightfit_gym.entity.enums.ChallengePeriod;
import com.rightfit.rightfit_gym.entity.enums.ChallengeType;
import lombok.Data;
import java.time.LocalDateTime;

@Data
public class ChallengeDto {
    private Long id;
    private String title;
    private String description;
    private ChallengeType type;
    private ChallengePeriod period;
    private Integer targetValue;
    private Integer rewardPoints;
    private String iconUrl;
    private LocalDateTime startDate;
    private LocalDateTime endDate;
    private boolean isAiGenerated;
}
