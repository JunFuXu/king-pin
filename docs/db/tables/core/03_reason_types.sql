-- 原因类型字典表
CREATE TABLE IF NOT EXISTS reason_type_dict (
    reason_type VARCHAR(20) PRIMARY KEY COMMENT '原因类型代码',
    reason_name VARCHAR(50) NOT NULL COMMENT '原因类型名称',
    category VARCHAR(20) COMMENT '分类(政策/行业/公司/技术)',
    description TEXT COMMENT '类型说明',
    is_active TINYINT(1) DEFAULT 1 COMMENT '是否启用',
    sort_order INT DEFAULT 0 COMMENT '排序',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_category (category),
    INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='原因类型字典表';

-- 添加表注释
ALTER TABLE reason_type_dict COMMENT = '原因类型字典表：涨停原因分类字典';

-- 预置常见涨停原因类型数据
INSERT IGNORE INTO reason_type_dict (reason_type, reason_name, category, description, sort_order) VALUES 
('policy', '政策利好', 'policy', '国家或地方政策支持', 1),
('industry_policy', '行业政策', 'policy', '特定行业政策利好', 2),
('regional_policy', '区域政策', 'policy', '区域发展规划政策', 3),
('industry', '行业利好', 'industry', '行业整体利好', 4),
('industry_cycle', '行业周期', 'industry', '行业景气度提升', 5),
('supply_demand', '供需变化', 'industry', '供需关系改善', 6),
('company_news', '公司公告', 'company', '公司发布重大公告', 7),
('performance', '业绩预增', 'company', '业绩大幅预增', 8),
('contract', '重大合同', 'company', '签订重大合同', 9),
('tech_breakthrough', '技术突破', 'company', '技术研发突破', 10),
('restructuring', '资产重组', 'company', '并购重组', 11),
('concept', '概念炒作', 'concept', '热点概念', 12),
('hot_concept', '热门概念', 'concept', '市场热门概念', 13),
('new_concept', '新概念', 'concept', '新兴概念题材', 14),
('technical', '技术突破', 'technical', '技术面突破', 15),
('breakthrough', '价格突破', 'technical', '关键技术位突破', 16),
('fund', '机构买入', 'capital', '机构大额买入', 17),
('hot_money', '游资炒作', 'capital', '知名游资参与', 18),
('north_money', '北向资金', 'capital', '北向资金流入', 19),
('news', '消息刺激', 'news', '媒体报道刺激', 20),
('rumor', '市场传闻', 'news', '市场传闻影响', 21),
('other', '其他原因', 'other', '其他未分类原因', 99);