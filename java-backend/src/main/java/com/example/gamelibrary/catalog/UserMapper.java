package com.example.gamelibrary.catalog;

import java.util.List;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;


@Mapper
public interface UserMapper {
    record UserRow(int userId, String username) { }

    List<UserRow> findAll();

    boolean existsById(@Param("userId") int userId);
}