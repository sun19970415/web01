package com.agileai;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Agile-AI Studio バックエンドアプリケーション起動クラス
 */
@SpringBootApplication
@MapperScan("com.agileai.mapper")
public class AgileAiApplication {
    public static void main(String[] args) {
        SpringApplication.run(AgileAiApplication.class, args);
    }
}