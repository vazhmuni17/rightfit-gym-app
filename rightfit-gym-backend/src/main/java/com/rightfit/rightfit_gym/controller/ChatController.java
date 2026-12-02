package com.rightfit.rightfit_gym.controller;

import com.rightfit.rightfit_gym.dto.chat.ChatRequest;
import com.rightfit.rightfit_gym.dto.chat.ChatResponse;
import com.rightfit.rightfit_gym.service.ChatService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/chat")
public class ChatController {

    private final ChatService chatService;

    public ChatController(ChatService chatService) {
        this.chatService = chatService;
    }

    @PostMapping
    public ResponseEntity<ChatResponse> chat(@RequestBody ChatRequest request) {
        return ResponseEntity.ok(chatService.getChatResponse(request.getMessage()));
    }
}
