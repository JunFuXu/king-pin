-- 交易执行记录表
CREATE TABLE IF NOT EXISTS trade_execution (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    signal_id BIGINT NOT NULL COMMENT '信号ID',
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    trade_date DATE NOT NULL COMMENT '交易日期',
    order_time DATETIME NOT NULL COMMENT '下单时间',
    order_price DECIMAL(10,3) COMMENT '下单价格',
    order_quantity INT COMMENT '下单数量',
    order_type TINYINT COMMENT '订单类型(1:限价,2:市价)',
    order_status TINYINT COMMENT '订单状态(1:待成交,2:部分成交,3:完全成交,4:已撤单)',
    filled_quantity INT COMMENT '成交数量',
    filled_price DECIMAL(10,3) COMMENT '成交价格',
    fill_time DATETIME COMMENT '成交时间',
    slippage DECIMAL(8,3) COMMENT '滑点',
    cancel_reason VARCHAR(200) COMMENT '撤单原因',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_signal_id (signal_id),
    INDEX idx_stock_date (stock_code, trade_date),
    INDEX idx_order_status (order_status),
    FOREIGN KEY (signal_id) REFERENCES decision_signals(id) ON DELETE CASCADE,
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='交易执行记录表';

-- 添加表注释
ALTER TABLE trade_execution COMMENT = '交易执行记录表：存储交易执行的具体记录';