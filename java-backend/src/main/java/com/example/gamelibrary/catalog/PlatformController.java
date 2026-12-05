package com.example.gamelibrary.catalog;


import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
public class PlatformController {

    private final PlatformMapper platformMapper;

    public PlatformController(PlatformMapper platformMapper) {
        this.platformMapper = platformMapper;
    }
    @GetMapping("/api/platforms")
    public List<PlatformMapper.PlatformRow> getPlatforms() {
        return platformMapper.findAll();
    }
}
