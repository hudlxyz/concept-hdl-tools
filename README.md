# Cadence Concept HDL 原理图脚本工具集

[![GitHub](https://img.shields.io/badge/GitHub-hudlxyz%2Fconcept--hdl--tools-blue?logo=github)](https://github.com/hudlxyz/concept-hdl-tools)

Cadence Allegro Design Entry HDL (Concept HDL) 16.6 原理图自动化脚本集合。

## 项目地址

- **GitHub**: [https://github.com/hudlxyz/concept-hdl-tools](https://github.com/hudlxyz/concept-hdl-tools)
- **克隆**: `git clone https://github.com/hudlxyz/concept-hdl-tools.git`

## 工具列表

### 1. rename_page_nets.tcl — 当前页面 net 信号名批量重命名

**功能**：将当前原理图页面中指定网络的信号名从旧名称批量修改为新名称。  
**注意**：修改的是当前页面中 wire 上显示的信号 label，而非全局信号定义。

#### 使用方法

**方法一：直接在命令窗口传入映射列表**
```tcl
source rename_page_nets.tcl
rename_page_nets {{DATA_IN DATA_INPUT} {CLK_OLD CLK_NEW}}
```

**方法二：通过映射文件**
```tcl
source rename_page_nets.tcl
rename_page_nets_from_file "mapping.txt"
```

映射文件格式（`mapping.txt`）：
```
# 这是注释行
DATA_IN   DATA_INPUT
CLK_OLD   CLK_NEW
RST_N     RESET_N
```

**方法三：交互式输入**
```tcl
source rename_page_nets.tcl
rename_page_nets_interactive
```

## License

MIT