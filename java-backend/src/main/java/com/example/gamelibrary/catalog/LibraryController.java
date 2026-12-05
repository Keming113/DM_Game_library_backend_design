package com.example.gamelibrary.catalog;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.JsonNode;
import jakarta.validation.Valid;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;

import java.util.List;
import java.util.Set;

@RestController
public class LibraryController {
    private static final Set<String> VALID_STATUSES = Set.of("Not Started", "Playing", "Completed","Dropped");

    private final UserMapper userMapper;
    private final LibraryMapper libraryMapper;
    private final LibraryService libraryService;

    public LibraryController(UserMapper userMapper, LibraryMapper libraryMapper, LibraryService libraryService) {
        this.userMapper = userMapper;
        this.libraryMapper = libraryMapper;
        this.libraryService = libraryService;
    }


    @GetMapping("/api/users/{userId}/library")
    public List<LibraryMapper.LibraryRow> getLibrary(
            @PathVariable("userId") int userId,
            @RequestParam(name = "status", required = false) String status,
            @RequestParam(name = "keyword", required = false) String keyword){

            if (userId <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "User ID must be a positive integer.");
        }
            if( status != null && !VALID_STATUSES.contains(status)){


                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid status value. Valid values are: " + VALID_STATUSES);
            }

        if (!userMapper.existsById(userId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "User not found.");
        }

        return libraryMapper.findByUser(userId, status, keyword==null?null:keyword.strip());


    }

    @PostMapping("/api/users/{userId}/library")
    @ResponseStatus(HttpStatus.CREATED)
    public LibraryMapper.LibraryRow addLibrary(
            @PathVariable("userId") int userId,
            @RequestBody JsonNode body){

        JsonNode version = body.path("gamePlatformId");

        if (!version.isIntegralNumber() || !version.canConvertToInt() || version.intValue() <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Game platform ID must be a positive integer.");
        }

        return libraryService.add(userId, version.intValue());
    }



    public record UpdateLibraryRequest(

            @NotNull String status,
            @NotNull @DecimalMin("0") @Digits(integer = 7, fraction = 1) BigDecimal playtimeHours,
            @Min(1) @Max(10) Integer rating
    ) {

    }


    @PutMapping("/api/users/{userId}/library/{entryId}")
    public LibraryMapper.LibraryRow updateLibrary(
            @PathVariable("userId") int userId,
            @PathVariable("entryId") int entryId,
            @Valid @RequestBody UpdateLibraryRequest request) {

        if (!VALID_STATUSES.contains(request.status())) {
            throw new ResponseStatusException( HttpStatus.BAD_REQUEST, "Invalid library status,the status must be: " +
                    "Not Started, Playing, Completed, or Dropped");
        }

        return libraryService.update(userId, entryId, request.status(), request.playtimeHours(), request.rating());
    }


    @DeleteMapping("/api/users/{userId}/library/{entryId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removeFromLibrary(
            @PathVariable("userId") int userId,
            @PathVariable("entryId") int entryId) {
        libraryService.remove(userId, entryId);
    }

    @GetMapping("/api/users/{userId}/stats")
    public LibraryService.StatisticsResponse getStatistics(
            @PathVariable("userId") int userId) {
        return libraryService.getStatistics(userId);
    }


}
