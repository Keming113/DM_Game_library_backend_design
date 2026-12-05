package com.example.gamelibrary.catalog;

import java.util.List;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface PlatformMapper {

    record PlatformRow(int platformId, String platformName) {}

    List<PlatformRow> findAll();
}