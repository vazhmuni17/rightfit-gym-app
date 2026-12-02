package com.rightfit.rightfit_gym.repository;

import com.rightfit.rightfit_gym.entity.OtpCode;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

public interface OtpRepository extends JpaRepository<OtpCode, Long> {

    /** Find the latest valid (unused) OTP for an email, sorted newest first. */
    @Query("SELECT o FROM OtpCode o WHERE o.email = :email AND o.used = false ORDER BY o.expiresAt DESC LIMIT 1")
    Optional<OtpCode> findLatestValid(@Param("email") String email);

    /** Delete all OTPs for an email (cleanup after successful reset). */
    @Modifying
    @Transactional
    @Query("DELETE FROM OtpCode o WHERE o.email = :email")
    void deleteAllByEmail(@Param("email") String email);
}
