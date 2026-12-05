package com.example.gamelibrary.catalog;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
public class UserController {
    private final UserMapper userMapper;

    public UserController(UserMapper userMapper) {
        this.userMapper = userMapper;
    }


    @GetMapping("/api/users")
    public List<UserMapper.UserRow> getAllUsers() {
        return userMapper.findAll();
    }
}
