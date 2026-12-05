package com.example.gamelibrary.catalog;

import java.math.BigDecimal;
import java.util.List;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface StatisticsMapper {

    record Totals(
            long collectedVersions,
            long differentGames,
            BigDecimal totalHours,
            long completedEntries
    ) {}

    record PlatformCount(int platformId, String platformName, long entryCount) {}

    Totals findTotals(@Param("userId") int userId);

    List<PlatformCount> findPlatformCounts(@Param("userId") int userId);
}