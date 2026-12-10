package com.agileai.entity;

import java.time.LocalDateTime;

/**
 * ユーザーエンティティ (usersテーブル対応)
 */
public class User {
    /** ユーザーID */
    private Long id;
    /** ログインID */
    private String username;
    /** ハッシュ化パスワード */
    private String password;
    /** 画面表示名 */
    private String displayName;
    /** 権限ロール (PM / DEV / QA) */
    private String role;
    /** 登録日時 */
    private LocalDateTime createdAt;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getDisplayName() { return displayName; }
    public void setDisplayName(String displayName) { this.displayName = displayName; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}