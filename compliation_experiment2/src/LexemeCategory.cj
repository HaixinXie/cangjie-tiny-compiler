package compliation_experiment2

// enum LexemeCategory {
//   NULL|              // 未知词
//   INTEGER_CONST|      // 整数常量
//   FLOAT_CONST|        // 实数常量
//   SCIENTIFIC_CONST|    // 科学记数法常量
//   NUMERIC_OPERATOR|    // 数值运算词
//   NOTE|                // 注释
//   STRING_CONST|        // 字符串常量
//   SPACE_CONST|         // 空格常量
//   COMPARE_OPERATOR|    // 比较运算词
//   ID|                  // 变量词
//   LOGIC_OPERATOR       // 逻辑运算词
// }

// Tiny语言词的属性
enum LexemeCategory {
    NULL |                 // 空
    RESERVED_WORD |        // 保留字
    SPECIAL_SYMBOL |       // 特殊符号
    NUMBER |               // 数
    IDENTIFIER |           // 标识符
    COMMENT |              // 注释
    WHITESPACE |           // 空白符
    ERROR                  // 新增 ERROR 类别
}