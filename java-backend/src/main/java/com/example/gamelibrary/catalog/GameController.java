package com.example.gamelibrary.catalog;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@RestController
public class GameController {
    private final GameMapper gameMapper;
    public GameController(GameMapper gameMapper) {
        this.gameMapper = gameMapper;

    }

    @GetMapping("/api/games")
    public List<GameMapper.GameRow> search(
            @RequestParam(name = "keyword", required = false) String keyword,
            @RequestParam(name = "genre", required = false) String genre,
            @RequestParam(name = "platformId", required = false) String platformId) {
        return gameMapper.search(
                keyword == null ? null : keyword.strip(),
                genre == null ? null : genre.strip(),
                parsePlatformId(platformId));
    }

    private static Integer parsePlatformId(String id){
        if (id == null) {
            return null;
        }
        if (id.matches("[0-9]+")) {
            try {
                int id2 = Integer.parseInt(id);

                if (id2 > 0) {
                    return id2;
                }
            } catch (NumberFormatException ignored) {

            }
        }

        throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Platform ID must be a positive integer.");
    }
}
