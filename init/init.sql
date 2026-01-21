-- =========================
-- schema
-- =========================
CREATE SCHEMA IF NOT EXISTS prod;
CREATE SCHEMA IF NOT EXISTS test;

SET search_path TO prod;

-- =========================
-- ① 組 assembly_group
-- =========================
CREATE SEQUENCE assembly_group_code_seq START 1;

CREATE TABLE assembly_group (
    id BIGSERIAL PRIMARY KEY,
    assembly_group_code TEXT NOT NULL DEFAULT
        ('G' || LPAD(nextval('assembly_group_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,
    name_normalized TEXT NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (assembly_group_code),
    UNIQUE (name_normalized)
);

-- =========================
-- ② 工程 process
-- =========================
CREATE SEQUENCE process_code_seq START 1;

CREATE TABLE process (
    id BIGSERIAL PRIMARY KEY,
    assembly_group_id BIGINT NOT NULL
        REFERENCES prod.assembly_group(id),
    process_code TEXT NOT NULL DEFAULT
        ('P' || LPAD(nextval('process_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,
    name_normalized TEXT NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (process_code),
    UNIQUE (assembly_group_id, name_normalized)
);

-- =========================
-- ③ 分類 category
-- =========================
CREATE SEQUENCE category_code_seq START 1;

CREATE TABLE category (
    id BIGSERIAL PRIMARY KEY,
    category_code TEXT NOT NULL DEFAULT
        ('C' || LPAD(nextval('category_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,
    name_normalized TEXT NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (category_code),
    UNIQUE (name_normalized)
);

-- =========================
-- ④ 部品 part
-- =========================
CREATE SEQUENCE part_code_seq START 1;

CREATE TABLE part (
    id BIGSERIAL PRIMARY KEY,
    part_code TEXT NOT NULL DEFAULT
        ('PT' || LPAD(nextval('part_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,
    name_normalized TEXT NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (part_code),
    UNIQUE (name_normalized)
);

-- =========================
-- ⑤ 記号 symbol
-- =========================
CREATE SEQUENCE symbol_code_seq START 1;

CREATE TABLE symbol (
    id BIGSERIAL PRIMARY KEY,
    symbol_code TEXT NOT NULL DEFAULT
        ('S' || LPAD(nextval('symbol_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,
    name_normalized TEXT NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (symbol_code),
    UNIQUE (name_normalized)
);

-- =========================
-- ⑥ モデル model
-- =========================
CREATE SEQUENCE model_code_seq START 1;

CREATE TABLE model (
    id BIGSERIAL PRIMARY KEY,
    model_code TEXT NOT NULL DEFAULT
        ('M' || LPAD(nextval('model_code_seq')::TEXT, 4, '0')),
    name TEXT NOT NULL,
    name_normalized TEXT NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (model_code),
    UNIQUE (name_normalized)
);
-- =========================
-- ⑦ setting_key
-- =========================
CREATE TABLE setting_key (
    id BIGSERIAL PRIMARY KEY,
    key_code TEXT NOT NULL,
    value_type TEXT NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (key_code)
);

-- =========================
-- ⑧ config_set
-- =========================
CREATE TABLE config_set (
    id BIGSERIAL PRIMARY KEY,
    process_id BIGINT NOT NULL REFERENCES prod.process(id),
    category_id BIGINT NOT NULL REFERENCES prod.category(id),
    part_id BIGINT NOT NULL REFERENCES prod.part(id),
    symbol_id BIGINT NOT NULL REFERENCES prod.symbol(id),
    model_id BIGINT REFERENCES prod.model(id),
    env TEXT NOT NULL,
    version INTEGER NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('active','inactive')),
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (process_id, category_id, part_id, symbol_id, model_id, env, version)
);

CREATE UNIQUE INDEX ux_config_set_active
ON prod.config_set (
    process_id, category_id, part_id, symbol_id, model_id, env
)
WHERE status = 'active';

-- =========================
-- ⑨ config_value
-- =========================
CREATE TABLE config_value (
    id BIGSERIAL PRIMARY KEY,
    config_set_id BIGINT NOT NULL REFERENCES prod.config_set(id),
    setting_key_id BIGINT NOT NULL REFERENCES prod.setting_key(id),
    value TEXT NOT NULL,
    UNIQUE (config_set_id, setting_key_id)
);

-- =========================
-- ⑩ symbol_layout
-- =========================
CREATE TABLE symbol_layout (
    id BIGSERIAL PRIMARY KEY,
    process_id BIGINT NOT NULL REFERENCES prod.process(id),
    part_id BIGINT NOT NULL REFERENCES prod.part(id),
    start_pos INTEGER NOT NULL,
    length INTEGER NOT NULL,
    version INTEGER NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('active','inactive')),
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (process_id, part_id, version)
);

CREATE UNIQUE INDEX ux_symbol_layout_active
ON prod.symbol_layout (process_id, part_id)
WHERE status = 'active';

-- =========================
-- 中間テーブル群
-- =========================
CREATE TABLE process_category (
    id BIGSERIAL PRIMARY KEY,
    process_id BIGINT NOT NULL REFERENCES prod.process(id),
    category_id BIGINT NOT NULL REFERENCES prod.category(id),
    sort_order INTEGER NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (process_id, category_id)
);

CREATE TABLE process_category_part (
    id BIGSERIAL PRIMARY KEY,
    process_id BIGINT NOT NULL REFERENCES prod.process(id),
    category_id BIGINT NOT NULL REFERENCES prod.category(id),
    part_id BIGINT NOT NULL REFERENCES prod.part(id),
    sort_order INTEGER NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (process_id, category_id, part_id)
);

CREATE TABLE process_part_symbol (
    id BIGSERIAL PRIMARY KEY,
    process_id BIGINT NOT NULL REFERENCES prod.process(id),
    part_id BIGINT NOT NULL REFERENCES prod.part(id),
    symbol_id BIGINT NOT NULL REFERENCES prod.symbol(id),
    sort_order INTEGER NOT NULL,
    deleted_at TIMESTAMP,
    UNIQUE (process_id, part_id, symbol_id)
);
-- =========================
-- test schema tables
-- =========================
SET search_path TO test;

-- ⑧ config_set（test）
CREATE TABLE config_set (
    id BIGSERIAL PRIMARY KEY,

    process_id  BIGINT NOT NULL REFERENCES prod.process(id),
    category_id BIGINT NOT NULL REFERENCES prod.category(id),
    part_id     BIGINT NOT NULL REFERENCES prod.part(id),
    symbol_id   BIGINT NOT NULL REFERENCES prod.symbol(id),
    model_id    BIGINT REFERENCES prod.model(id),

    version INTEGER NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('active','inactive')),
    created_at TIMESTAMP NOT NULL DEFAULT now(),

    UNIQUE (process_id, category_id, part_id, symbol_id, model_id, version)
);

CREATE UNIQUE INDEX ux_config_set_active
ON test.config_set (
    process_id, category_id, part_id, symbol_id, model_id
)
WHERE status = 'active';

-- ⑨ config_value（test）
CREATE TABLE config_value (
    id BIGSERIAL PRIMARY KEY,
    config_set_id BIGINT NOT NULL REFERENCES test.config_set(id),
    setting_key_id BIGINT NOT NULL REFERENCES prod.setting_key(id),
    value TEXT NOT NULL,
    UNIQUE (config_set_id, setting_key_id)
);

-- ⑩ symbol_layout（test）
CREATE TABLE symbol_layout (
    id BIGSERIAL PRIMARY KEY,

    process_id BIGINT NOT NULL REFERENCES prod.process(id),
    part_id    BIGINT NOT NULL REFERENCES prod.part(id),

    start_pos INTEGER NOT NULL,
    length    INTEGER NOT NULL,

    version INTEGER NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('active','inactive')),
    created_at TIMESTAMP NOT NULL DEFAULT now(),

    UNIQUE (process_id, part_id, version)
);

CREATE UNIQUE INDEX ux_symbol_layout_active
ON test.symbol_layout (process_id, part_id)
WHERE status = 'active';