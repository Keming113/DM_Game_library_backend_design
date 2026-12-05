package com.example.gamelibrary.catalog;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.springframework.web.bind.annotation.RequestParam;

import java.math.BigDecimal;
import java.util.List;

@Mapper
public interface LibraryMapper {
    record LibraryRow(int entryId, int userId, int gamePlatformId,
                      int gameId, String gameName, String genre,
                      int platformId, String platformName, String status,
                      BigDecimal playtimeHours, Integer rating) { }

    List<LibraryRow> findByUser(
            @Param("userId") int userId,
            @Param("status") String status,
            @Param("keyword") String keyword
    );

    class NewEntry {
        public final int userId;
        public final int gamePlatformId;
        public Integer entryId;

        public NewEntry(int userId, int gamePlatformId) {
            this.userId = userId;
            this.gamePlatformId = gamePlatformId;
        }
    }

    boolean gamePlatformExists(@Param("gamePlatformId") int gamePlatformId);

    // create a new record in the user's library
    int insert(NewEntry entry);

    //find a record by userId and entryId
    LibraryRow findEntry(@Param("userId") int userId,
                         @Param("entryId") int entryId);

    // select for update to lock the row
    Integer lockEntry(@Param("userId") int userId, @Param("entryId") int entryId);
    //update
    int updateProgress(@Param("userId") int userId, @Param("entryId") int entryId,
                       @Param("status") String status, @Param("playtimeHours") BigDecimal playtimeHours,
                       @Param("rating") Integer rating);

    //deletion
    int deleteEntry(@Param("userId") int userId,
                    @Param("entryId") int entryId);
}
