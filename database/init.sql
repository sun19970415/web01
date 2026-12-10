-- ==========================================================
-- Agile-AI Studio データベース初期構築スクリプト (MySQL 8.0+)
-- 作成者: 孫 朕 (Sun Zhen)
-- ==========================================================
DROP DATABASE IF EXISTS agile_ai_studio;
CREATE DATABASE agile_ai_studio CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE agile_ai_studio;

-- 1. ユーザーマスタ (users)：PM / DEV / QA の三権分立ロール管理
CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT 'ユーザーID',
    username VARCHAR(50) NOT NULL UNIQUE COMMENT 'ログインID',
    password VARCHAR(255) NOT NULL COMMENT 'ハッシュ化パスワード(初期値: Password123!)',
    display_name VARCHAR(50) NOT NULL COMMENT '画面表示名',
    role ENUM('PM', 'DEV', 'QA') NOT NULL COMMENT '権限ロール(PM:管理者 / DEV:開発 / QA:品質保証)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '登録日時'
) ENGINE=InnoDB COMMENT='ユーザーマスタ';

-- 2. チケットテーブル (tickets)：機能開発・バグ管理および5段階ステータス遷移
CREATE TABLE tickets (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT 'チケットID',
    ticket_key VARCHAR(20) NOT NULL UNIQUE COMMENT 'チケット管理番号(例: AG-101)',
    title VARCHAR(150) NOT NULL COMMENT '件名',
    description TEXT COMMENT '詳細内容・再現手順',
    type ENUM('FEATURE', 'BUG') NOT NULL DEFAULT 'FEATURE' COMMENT '種別(FEATURE:機能開発 / BUG:不具合)',
    priority ENUM('HIGH', 'MEDIUM', 'LOW') NOT NULL DEFAULT 'MEDIUM' COMMENT '優先度(高/中/低)',
    status ENUM('TODO', 'IN_PROGRESS', 'IN_QA', 'DONE', 'CANCELED') NOT NULL DEFAULT 'TODO' COMMENT 'ステータス',
    estimated_hours DECIMAL(5,1) DEFAULT 0.0 COMMENT '予定工数(時間)',
    creator_id BIGINT NOT NULL COMMENT '起票者ID',
    assignee_id BIGINT NULL COMMENT '担当者ID(未着手時はNULL)',
    reject_reason TEXT NULL COMMENT '最新の差戻し・取消・再オープン理由',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '起票日時',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '最終更新日時',
    CONSTRAINT fk_tickets_creator FOREIGN KEY (creator_id) REFERENCES users(id),
    CONSTRAINT fk_tickets_assignee FOREIGN KEY (assignee_id) REFERENCES users(id)
) ENGINE=InnoDB COMMENT='チケット管理テーブル';

-- 3. チケット変更履歴テーブル (ticket_histories)：操作監査および差戻し理由の証跡管理
CREATE TABLE ticket_histories (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '履歴ID',
    ticket_id BIGINT NOT NULL COMMENT '対象チケットID',
    operator_id BIGINT NOT NULL COMMENT '操作実行者ID',
    from_status VARCHAR(20) NULL COMMENT '変更前ステータス(新規起票時はNULL)',
    to_status VARCHAR(20) NOT NULL COMMENT '変更後ステータス',
    action_name VARCHAR(50) NOT NULL COMMENT '操作種別(新規起票/着手/レビュー依頼/差戻し/承認完了/取消/再オープン)',
    comment TEXT NULL COMMENT '操作コメント・差戻し理由',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '操作日時',
    CONSTRAINT fk_history_ticket FOREIGN KEY (ticket_id) REFERENCES tickets(id) ON DELETE CASCADE,
    CONSTRAINT fk_history_operator FOREIGN KEY (operator_id) REFERENCES users(id)
) ENGINE=InnoDB COMMENT='チケット変更履歴テーブル';

-- 4. 作業工数実績テーブル (work_logs)：日次工数記録および進捗予実管理
CREATE TABLE work_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '工数実績ID',
    ticket_id BIGINT NOT NULL COMMENT '対象チケットID',
    user_id BIGINT NOT NULL COMMENT '作業者ID',
    spent_hours DECIMAL(4,1) NOT NULL COMMENT '実績工数(時間)',
    work_date DATE NOT NULL COMMENT '作業実施日',
    note VARCHAR(255) NULL COMMENT '作業内容メモ',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '登録日時',
    CONSTRAINT fk_worklog_ticket FOREIGN KEY (ticket_id) REFERENCES tickets(id) ON DELETE CASCADE,
    CONSTRAINT fk_worklog_user FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB COMMENT='作業工数実績テーブル';

-- 5. AIセキュリティ監査ログテーブル (ai_audit_logs)：個人情報マスキング件数および推論モード記録
CREATE TABLE ai_audit_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '監査ログID',
    user_id BIGINT NOT NULL COMMENT '実行ユーザーID',
    scene_type ENUM('MEETING_SPLIT', 'ERROR_DIAGNOSIS') NOT NULL COMMENT '利用シーン(議事録タスク分解/エラーログ解析)',
    masked_count INT NOT NULL DEFAULT 0 COMMENT '正規表現による機密情報マスキング件数',
    inference_mode VARCHAR(30) NOT NULL COMMENT '推論モード(OLLAMA_LOCAL / DEMO_FALLBACK)',
    prompt_preview VARCHAR(255) NOT NULL COMMENT 'マスキング済プロンプト抜粋',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '実行日時',
    CONSTRAINT fk_aiaudit_user FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB COMMENT='AIセキュリティ監査ログテーブル';

-- ==========================================================
-- 初期テストデータ投入 (全アカウント共通パスワード: Password123!)
-- ==========================================================
INSERT INTO users (id, username, password, display_name, role) VALUES
(1, 'pm_tanaka',    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', '田中 健太 (PM)',  'PM'),
(2, 'dev_suzuki',   '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', '鈴木 一郎 (DEV)', 'DEV'),
(3, 'dev_sato',     '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', '佐藤 美咲 (DEV)', 'DEV'),
(4, 'qa_takahashi', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', '高橋 翔太 (QA)',  'QA');

INSERT INTO tickets (id, ticket_key, title, description, type, priority, status, estimated_hours, creator_id, assignee_id, reject_reason) VALUES
(1, 'AG-101', 'ログイン認証およびロール別トークン発行APIの実装', 'POST /api/auth/login を実装し、認証成功時にユーザー情報とトークンを返却する。', 'FEATURE', 'HIGH', 'DONE', 8.0, 1, 2, NULL),
(2, 'AG-102', 'チケットステータス遷移における権限チェック機能の実装', 'DEVロールによる直接完了(DONE)への遷移を禁止し、差戻し時は理由入力を必須とする。', 'FEATURE', 'HIGH', 'IN_QA', 6.0, 1, 2, NULL),
(3, 'AG-103', '狭小画面(1280px以下)におけるカンバンカード文字はみ出し修正', '長文タイトル入力時に自動折り返しが効かず、操作ボタンと重なるレイアウト崩れを修正する。', 'BUG', 'MEDIUM', 'IN_PROGRESS', 3.0, 4, 3, 'QA検証にて1280px解像度で一部ボタン干渉が再現したため差戻し。'),
(4, 'AG-104', 'ローカルLLM連携による議事録自動タスク分解機能の実装', 'ローカルOllama APIと連携し、未起動時はルールベース(Demo Fallback)へ自動切替する。', 'FEATURE', 'HIGH', 'TODO', 10.0, 1, NULL, NULL),
(5, 'AG-105', '旧形式CSV一括エクスポート機能（仕様変更により取消）', 'レビューの結果、フェーズ1では画面フィルタリング機能を優先するため起票を取り消す。', 'FEATURE', 'LOW', 'CANCELED', 4.0, 1, NULL, '開発着手前にPM判断で取消：フェーズ1ではコア機能の品質を優先するため。');

INSERT INTO ticket_histories (ticket_id, operator_id, from_status, to_status, action_name, comment) VALUES
(1, 1, NULL, 'TODO', '新規起票', '認証基盤タスクを新規起票'),
(1, 2, 'TODO', 'IN_PROGRESS', '着手', '鈴木が担当として着手'),
(1, 2, 'IN_PROGRESS', 'IN_QA', 'レビュー依頼', '単体テスト完了のためQA確認を依頼'),
(1, 4, 'IN_QA', 'DONE', '承認・完了', '結合テストおよび異常系認証チェック完了'),
(3, 4, NULL, 'TODO', '新規起票', '画面表示崩れの不具合を起票'),
(3, 3, 'TODO', 'IN_PROGRESS', '着手', '佐藤が原因調査・修正に着手'),
(3, 3, 'IN_PROGRESS', 'IN_QA', 'レビュー依頼', 'CSSの折り返しプロパティを追加修正'),
(3, 4, 'IN_QA', 'IN_PROGRESS', '差戻し', 'QA検証にて1280px解像度で一部ボタン干渉が再現したため差戻し。'),
(5, 1, 'TODO', 'CANCELED', '取消', '開発着手前にPM判断で取消：フェーズ1ではコア機能の品質を優先するため。');

INSERT INTO work_logs (ticket_id, user_id, spent_hours, work_date, note) VALUES
(1, 2, 4.5, '2026-12-08', 'Spring Boot 認証コントローラおよびBCrypt検証ロジック実装'),
(1, 2, 3.5, '2026-12-09', 'フロントエンド連携および異常系テスト実施'),
(2, 2, 5.0, '2026-12-10', 'ステータス遷移マトリクス判定処理の実装');