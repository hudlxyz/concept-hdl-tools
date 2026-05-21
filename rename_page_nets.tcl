###############################################################################
#
# 文件名: rename_page_nets.tcl
# 适用: Cadence Allegro Design Entry HDL (Concept HDL) 16.6
# 功能: 将当前原理图页面中指定网络的信号名从旧名称批量改为新名称
#       注意：修改的是当前页面的 net 信号名（wire上的label），不是全局信号定义
#
# 使用方法:
#   方法一：在 Concept HDL 命令窗口输入
#     source rename_page_nets.tcl
#     rename_page_nets {{旧信号1 新信号1} {旧信号2 新信号2} ...}
#
#   方法二：通过映射文件
#     source rename_page_nets.tcl
#     rename_page_nets_from_file "mapping.txt"
#
#   映射文件格式（每行一对，空格或Tab分隔）:
#    旧信号名  新信号名
#    DATA_IN   DATA_INPUT
#    CLK_OLD   CLK_NEW
#
###############################################################################

#==========================================================
# 核心函数：重命名当前页面的 net 信号名
# 参数：
#   mapping_list - 列表，每对为 {旧信号名 新信号名}
#   例如: {{DATA_IN DATA_INPUT} {CLK_OLD CLK_NEW}}
# 返回值：
#   成功修改的个数
#==========================================================
proc rename_page_nets {mapping_list} {
    set mod_count 0
    
    # 检查参数
    if {[llength $mapping_list] == 0} {
        puts "错误：信号名映射列表为空！"
        puts "用法：rename_page_nets {{旧信号1 新信号1} {旧信号2 新信号2} ...}"
        return 0
    }
    
    # 检查是否有打开的 design
    if {[catch {dbOpenDesign "" 0} design_id]} {
        puts "错误：无法获取当前设计，请确认已打开一个原理图设计。"
        return 0
    }
    
    # 获取当前 page
    set page_id [dbGetCurrentPage]
    if {$page_id == 0} {
        puts "错误：无法获取当前页面，请确认已打开原理图页面。"
        dbCloseDesign $design_id
        return 0
    }
    
    puts "=========================================="
    puts "当前页面: [dbGetPageName $page_id]"
    puts "开始遍历当前页面的所有 nets，查找匹配的信号名..."
    puts "=========================================="
    
    # 遍历当前页面的所有 nets
    set net_id [dbGetFirstNet $page_id]
    set found_any 0
    
    while {$net_id != 0} {
        # 获取 net 显示的信号名（用户指定的名称，不是内部网络名）
        set signal_name [dbGetNetSignalName $net_id]
        
        # 如果信号名不为空，检查是否在映射列表中
        if {[string length $signal_name] > 0} {
            foreach pair $mapping_list {
                set old_name [lindex $pair 0]
                set new_name [lindex $pair 1]
                
                if {$signal_name == $old_name} {
                    # 找到匹配，执行重命名
                    set ret [catch {dbSetNetSignalName $net_id $new_name} err_msg]
                    
                    if {$ret == 0} {
                        incr mod_count
                        set found_any 1
                        puts "  [format "✓  #%-3d: %-25s -> %s" $mod_count $signal_name $new_name]"
                    } else {
                        puts "  [format "✗  失败: %-25s -> %s (错误: %s)" $signal_name $new_name $err_msg]"
                    }
                    break
                }
            }
        }
        
        set net_id [dbGetNextNet $net_id]
    }
    
    if {$found_any == 0} {
        puts "未在当前页面找到与映射列表匹配的信号名。"
        puts "当前页面中已有的信号名列表："
        # 重新遍历一次，列出所有信号名供参考
        set net_id [dbGetFirstNet $page_id]
        while {$net_id != 0} {
            set sn [dbGetNetSignalName $net_id]
            if {[string length $sn] > 0} {
                puts "  - $sn"
            }
            set net_id [dbGetNextNet $net_id]
        }
    }
    
    puts "=========================================="
    puts "操作完成！共成功修改 $mod_count 个 net 信号名。"
    puts "=========================================="
    
    dbCloseDesign $design_id
    return $mod_count
}


#==========================================================
# 辅助函数：从映射文件读取名称对并执行重命名
# 参数：
#   filename - 映射文件路径（绝对路径或相对路径）
#==========================================================
proc rename_page_nets_from_file {filename} {
    # 检查文件是否存在
    if {![file exists $filename]} {
        puts "错误：文件 '$filename' 不存在！"
        return 0
    }
    
    # 打开文件
    if {[catch {open $filename r} fp]} {
        puts "错误：无法打开文件 '$filename'！"
        return 0
    }
    
    set mapping_list {}
    set line_num 0
    
    while {[gets $fp line] >= 0} {
        incr line_num
        
        # 去掉首尾空格
        set line [string trim $line]
        
        # 跳过空行和注释行（以 # 或 ; 开头）
        if {[string length $line] == 0} {continue}
        if {[string match {#*} $line]} {continue}
        if {[string match {;*} $line]} {continue}
        
        # 按空格或Tab分割
        set parts [regexp -all -inline {\S+} $line]
        set part_count [llength $parts]
        
        if {$part_count == 2} {
            set old_name [lindex $parts 0]
            set new_name [lindex $parts 1]
            lappend mapping_list [list $old_name $new_name]
        } elseif {$part_count > 2} {
            puts "警告：第 $line_num 行包含多余字段，已跳过: $line"
        } else {
            puts "警告：第 $line_num 行格式无效（需要「旧信号名 新信号名」），已跳过: $line"
        }
    }
    
    close $fp
    
    if {[llength $mapping_list] == 0} {
        puts "错误：文件中未找到有效的信号名映射对！"
        puts "每行格式：旧信号名 新信号名"
        return 0
    }
    
    puts "从文件 '$filename' 读取了 [llength $mapping_list] 个映射对："
    foreach pair $mapping_list {
        puts "  [lindex $pair 0] -> [lindex $pair 1]"
    }
    
    # 调用核心函数执行重命名
    return [rename_page_nets $mapping_list]
}


#==========================================================
# 交互模式：手动输入映射对
#==========================================================
proc rename_page_nets_interactive {} {
    puts ""
    puts "=========================================="
    puts "交互式信号名替换（输入空行结束）"
    puts "=========================================="
    
    set mapping_list {}
    
    while {1} {
        puts -nonewline "请输入「旧信号名 新信号名」（直接回车结束输入）: "
        flush stdout
        set input [gets stdin]
        set input [string trim $input]
        
        if {[string length $input] == 0} {
            break
        }
        
        set parts [regexp -all -inline {\S+} $input]
        if {[llength $parts] == 2} {
            set old_name [lindex $parts 0]
            set new_name [lindex $parts 1]
            lappend mapping_list [list $old_name $new_name]
            puts "  已添加：$old_name -> $new_name"
        } else {
            puts "  格式错误，请用空格分隔 旧信号名 和 新信号名。"
        }
    }
    
    if {[llength $mapping_list] == 0} {
        puts "未输入任何映射对，操作取消。"
        return 0
    }
    
    puts "共计 [llength $mapping_list] 个映射对，开始执行..."
    return [rename_page_nets $mapping_list]
}


#==========================================================
# 帮助信息
#==========================================================
proc rename_page_nets_help {} {
    puts ""
    puts "======================================================================"
    puts " Cadence Concept HDL 16.6 - 原理图当前页面网络信号名批量修改工具"
    puts "======================================================================"
    puts "功能：将当前原理图页面中的 net 信号名从旧名称批量修改为新名称。"
    puts "      修改的是页面中 wire 上显示的信号 label，而非全局信号定义。"
    puts ""
    puts "使用方法："
    puts ""
    puts "  # 1) 在 Concept HDL 命令窗口中："
    puts "  > source rename_page_nets.tcl"
    puts ""
    puts "  # 2) 直接传入映射列表："
    puts "  > rename_page_nets {{DATA_IN DATA_INPUT} {CLK_OLD CLK_NEW}}"
    puts ""
    puts "  # 3) 从映射文件读取："
    puts "  > rename_page_nets_from_file \"C:/mapping.txt\""
    puts ""
    puts "  # 4) 交互式输入："
    puts "  > rename_page_nets_interactive"
    puts ""
    puts "  # 5) 查看帮助："
    puts "  > rename_page_nets_help"
    puts ""
    puts "映射文件格式 (mapping.txt)："
    puts "  # 这是注释行"
    puts "  DATA_IN   DATA_INPUT"
    puts "  CLK_OLD   CLK_NEW"
    puts "  RST_N     RESET_N"
    puts "======================================================================"
    puts ""
}


# 加载时显示提示
puts ""
puts "----------------------------------------------------------------------"
puts " rename_page_nets.tcl 已加载"
puts " 输入 rename_page_nets_help  查看帮助"
puts "----------------------------------------------------------------------"
puts ""