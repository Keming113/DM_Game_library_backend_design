package com.example.gamelibrary.catalog;

import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import java.math.RoundingMode;
import java.util.List;
import java.math.BigDecimal;

@Service
public class LibraryService {

    private final UserMapper userMapper;
    private final LibraryMapper libraryMapper;
    private final StatisticsMapper statisticsMapper;

    public LibraryService(UserMapper userMapper, LibraryMapper libraryMapper, StatisticsMapper statisticsMapper) {
        this.statisticsMapper = statisticsMapper;
        this.userMapper = userMapper;
        this.libraryMapper = libraryMapper;
    }


    // Add function
    @Transactional
    public LibraryMapper.LibraryRow add(int userId, int gamePlatformId) {

        requirePositiveId(gamePlatformId, "Game Platform ID");
        requireExistingUser(userId);
        if (!libraryMapper.gamePlatformExists(gamePlatformId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Game version not found.");
        }

        LibraryMapper.NewEntry entry = new LibraryMapper.NewEntry(userId, gamePlatformId);

        try {
            libraryMapper.insert(entry);

        } catch (DuplicateKeyException e) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "This game version is already in the library.");
        }
//
        LibraryMapper.LibraryRow saved = libraryMapper.findEntry(userId, entry.entryId);

        if (saved == null) {
            throw new IllegalStateException("Could not read the new library entry.");
        }
        return saved;

    }


    //Update function
    @Transactional
    public LibraryMapper.LibraryRow update(int userId, int entryId, String status, BigDecimal playtimeHours, Integer rating) {

        requirePositiveId(entryId, "Library Entry ID");
        requireExistingUser(userId);

        if ("Not Started".equals(status) && (playtimeHours.signum() != 0 || rating != null)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Not Started requires zero hours and no rating.");
        }

        if (libraryMapper.lockEntry(userId, entryId) == null) {
            throw new ResponseStatusException(  HttpStatus.NOT_FOUND, "Library entry not found.");
        }

        libraryMapper.updateProgress(userId, entryId, status, playtimeHours, rating);
        return libraryMapper.findEntry(userId, entryId);
    }

    //Remove entry function
    public void remove(int userId, int entryId) {
        requirePositiveId(userId, "User ID");
        requirePositiveId(entryId, "Library Entry ID");
        requireExistingUser(userId);

        int deleted = libraryMapper.deleteEntry(userId, entryId);

        if (deleted == 0) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Library entry is not found.");
        }
    }




    public record StatisticsResponse(
            int userId,
            long collectedVersions,
            long differentGames,
            BigDecimal totalHours,
            long completedEntries,
            BigDecimal completionRatePercent,
            List<StatisticsMapper.PlatformCount> platformCounts
    ) {}


    // Get statistics function
    @Transactional(readOnly = true)
    public StatisticsResponse getStatistics(int userId) {

        requirePositiveId(userId, "User ID");
        requireExistingUser(userId);

        StatisticsMapper.Totals totals = statisticsMapper.findTotals(userId);
        BigDecimal completionRate = BigDecimal.ZERO.setScale(1);

        if (totals.collectedVersions() > 0) {
            completionRate = BigDecimal.valueOf(totals.completedEntries())
                    .multiply(BigDecimal.valueOf(100))
                    .divide(BigDecimal.valueOf(totals.collectedVersions()), 1, RoundingMode.HALF_UP);
        }

        return new StatisticsResponse(
                userId, totals.collectedVersions(),
                totals.differentGames(), totals.totalHours(), totals.completedEntries(),
                completionRate, statisticsMapper.findPlatformCounts(userId)
        );
    }


    private static void requirePositiveId(int id, String label) {
        if (id <= 0) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST, label + " must be a positive integer.");
        }
    }

    private void requireExistingUser(int userId) {
        requirePositiveId(userId, "User ID");
        if (!userMapper.existsById(userId)) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND, "User not found.");
        }
    }
}