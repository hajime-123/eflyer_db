-- ① 組（assembly_group）
CREATE SEQUENCE assembly_group_code_seq START 1;
CREATE TABLE assembly_group (
    id BIGSERIAL PRIMARY KEY,
    assembly_group_code TEXT NOT NULL DEFAULT
        ('G' || LPAD(nextval('assembly_group_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,               -- 表示名:1組;
    name_normalized TEXT NOT NULL,    -- 正規化名:group_1
    deleted_at TIMESTAMP,
    UNIQUE (assembly_group_code),
    UNIQUE (name_normalized)
);

-- ② 工程（process）
CREATE SEQUENCE process_code_seq START 1;
CREATE TABLE process (
    id BIGSERIAL PRIMARY KEY,
    assembly_group_id BIGINT NOT NULL
        REFERENCES assembly_group(id),
    process_code TEXT NOT NULL DEFAULT
        ('P' || LPAD(nextval('process_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,               -- 第一工程
    name_normalized TEXT NOT NULL,    -- dai1_koutei
    deleted_at TIMESTAMP,
    UNIQUE (process_code),
    UNIQUE (assembly_group_id, name_normalized)
);

-- ③ 分類（category）
CREATE SEQUENCE category_code_seq START 1;
CREATE TABLE category (
    id BIGSERIAL PRIMARY KEY,
    category_code TEXT NOT NULL DEFAULT
        ('C' || LPAD(nextval('category_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,               -- ECU1
    name_normalized TEXT NOT NULL,    -- ecu1
    deleted_at TIMESTAMP,
    UNIQUE (category_code),
    UNIQUE (name_normalized)
);

-- ④ 部品（part）
CREATE SEQUENCE part_code_seq START 1;
CREATE TABLE part (
    id BIGSERIAL PRIMARY KEY,
    part_code TEXT NOT NULL DEFAULT
        ('PT' || LPAD(nextval('part_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,               -- ECU_上
    name_normalized TEXT NOT NULL,    -- ecu_upper
    deleted_at TIMESTAMP,
    UNIQUE (part_code),
    UNIQUE (name_normalized)
);

-- ⑤ 記号（symbol）
CREATE SEQUENCE symbol_code_seq START 1;
CREATE TABLE symbol (
    id BIGSERIAL PRIMARY KEY,
    symbol_code TEXT NOT NULL DEFAULT
        ('S' || LPAD(nextval('symbol_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,               -- A1
    name_normalized TEXT NOT NULL,    -- a1
    deleted_at TIMESTAMP,
    UNIQUE (symbol_code),
    UNIQUE (name_normalized)
);

-- ⑥ モデル（model）
CREATE SEQUENCE model_code_seq START 1;
CREATE TABLE model (
    id BIGSERIAL PRIMARY KEY,
    model_code TEXT NOT NULL DEFAULT
        ('M' || LPAD(nextval('model_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,               -- 型番Aなど
    name_normalized TEXT NOT NULL,    -- kataban_a
    deleted_at TIMESTAMP,
    UNIQUE (model_code),
    UNIQUE (name_normalized)
);

-- ⑦ 設定キー定義（setting_key)
CREATE TABLE setting_key (
    id BIGSERIAL PRIMARY KEY,
    key_code TEXT NOT NULL,   -- display_color / rfid
    value_type TEXT NOT NULL, -- text / int / enum
    deleted_at TIMESTAMP,
    UNIQUE (key_code)
);

-- ⑧ 設定本体config_set（本体）
CREATE TABLE config_set (
    id BIGSERIAL PRIMARY KEY,
    process_id BIGINT NOT NULL REFERENCES process(id),
    category_id BIGINT NOT NULL REFERENCES category(id),
    part_id BIGINT NOT NULL REFERENCES part(id),
    symbol_id BIGINT NOT NULL REFERENCES symbol(id),
    model_id BIGINT REFERENCES model(id), -- NULL=共通
    env TEXT NOT NULL,        -- prod / test
    version INTEGER NOT NULL,
    status TEXT NOT NULL,     -- active / inactive
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (process_id, category_id, part_id, symbol_id, model_id, env, version)
);
CREATE UNIQUE INDEX uniq_active_config
ON config_set (process_id, category_id, part_id, symbol_id, model_id, env)
WHERE status = 'active';

-- ⑨ 設定内容（config_value）
CREATE TABLE config_value (
    id BIGSERIAL PRIMARY KEY,
    config_set_id BIGINT NOT NULL REFERENCES config_set(id),
    setting_key_id BIGINT NOT NULL REFERENCES setting_key(id),
    value TEXT NOT NULL,
    UNIQUE (config_set_id, setting_key_id)
);

-- ① 工程 × 分類（カテゴリ）＋表示順
CREATE TABLE process_category (
    id BIGSERIAL PRIMARY KEY,
    process_id BIGINT NOT NULL REFERENCES process(id),
    category_id BIGINT NOT NULL REFERENCES category(id),
    sort_order INTEGER NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (process_id, category_id)
);
-- ② 工程 × 分類 × 部品（順番）
CREATE TABLE process_category_part (
    id BIGSERIAL PRIMARY KEY,
    process_id BIGINT NOT NULL REFERENCES process(id),
    category_id BIGINT NOT NULL REFERENCES category(id),
    part_id BIGINT NOT NULL REFERENCES part(id),
    sort_order INTEGER NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (process_id, category_id, part_id)
);
-- ③ 工程 × 部品 × 記号
CREATE TABLE process_part_symbol (
    id BIGSERIAL PRIMARY KEY,
    process_id BIGINT NOT NULL REFERENCES process(id),
    part_id BIGINT NOT NULL REFERENCES part(id),
    symbol_id BIGINT NOT NULL REFERENCES symbol(id),
    sort_order INTEGER NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (process_id, part_id, symbol_id)
);