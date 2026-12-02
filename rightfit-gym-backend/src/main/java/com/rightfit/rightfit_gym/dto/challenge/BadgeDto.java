package com.rightfit.rightfit_gym.dto.challenge;

import com.rightfit.rightfit_gym.entity.enums.BadgeCategory;
import lombok.Data;
import java.time.LocalDateTime;

@Data
public class BadgeDto {
    private Long id;
    private String name;
    private String description;
    private String imageUrl;
    private BadgeCategory category;
    private Integer pointsRequired;
    private LocalDateTime awardedAt; // null if not yet earned
}
