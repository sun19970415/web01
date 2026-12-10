package com.agileai.config;

import com.agileai.mapper.UserMapper;
import jakarta.annotation.PostConstruct;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Component;

/**
 * アプリ起動時の検証用アカウントパスワード整合性チェッククラス
 */
@Component
public class DataInitializer {

    private final UserMapper userMapper;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    public DataInitializer(UserMapper userMapper) {
        this.userMapper = userMapper;
    }

    @PostConstruct
    public void initTestPasswords() {
        // 初期テストアカウントのパスワードを統一ハッシュ値で同期
        String encoded = passwordEncoder.encode("Password123!");
        userMapper.resetAllPasswords(encoded);
    }
}