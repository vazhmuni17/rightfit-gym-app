package com.rightfit.rightfit_gym.dto.challenge;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class PersonalBestDto {
    private Long id;
    private String activityName;
    private Double value;
    private String unit;
    private LocalDateTime achievedAt;
}
