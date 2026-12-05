package com.example.gamelibrary.catalog;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface GameMapper {
    record GameRow(int gamePlatformId, int gameId, String gameName,
                   String genre, int platformId, String platformName){

    }

    List<GameRow> search(@Param("keyword") String keyword,
                         @Param("genre") String genre,
                         @Param("platformId") Integer platformId);

}
