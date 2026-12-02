package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.entity.Notification;
import com.rightfit.rightfit_gym.service.NotificationService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/notifications")
public class NotificationController {

    private final NotificationService service;

    public NotificationController(NotificationService service) {
        this.service = service;
    }

    @GetMapping("/my")
    public ResponseEntity<?> my(Authentication auth) {
        return ResponseEntity.ok(service.myNotifications(auth.getName()));
    }

    @GetMapping("/all")
    public ResponseEntity<?> all() {
        return ResponseEntity.ok(service.all());
    }

    @PostMapping("/send/{userId}")
    public ResponseEntity<?> send(
            @PathVariable Long userId,
            @RequestBody Notification notification) {
        return ResponseEntity.ok(service.sendToUser(userId, notification));
    }

    @PutMapping("/read/{id}")
    public ResponseEntity<?> read(@PathVariable Long id) {
        return ResponseEntity.ok(service.markAsRead(id));
    }

    @PutMapping("/read-all")
    public ResponseEntity<?> readAll(Authentication auth) {
        service.markAllAsRead(auth.getName());
        return ResponseEntity.ok("All marked as read");
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(@PathVariable Long id) {
        service.deleteNotification(id);
        return ResponseEntity.ok("Notification deleted");
    }
}