package com.agileai.mapper;

import com.agileai.entity.User;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;
import java.util.List;

/**
 * ユーザーマスタデータアクセスインターフェース
 */
@Mapper
public interface UserMapper {

    @Select("SELECT * FROM users WHERE username = #{username}")
    User findByUsername(@Param("username") String username);

    @Select("SELECT id, username, display_name, role FROM users ORDER BY id ASC")
    List<User> findAllSafe();

    @Update("UPDATE users SET password = #{password}")
    void resetAllPasswords(@Param("password") String encodedPassword);
}