###############################################################################
#
# File: rename_page_nets.tcl
# Target: Cadence Allegro Design Entry HDL (Concept HDL) 16.6
# Description: Batch rename net signal names on the current schematic page
#              NOTE: Only modifies wire labels on the current page, NOT the
#              global signal definitions.
#
# Usage:
#   Method 1: In Concept HDL command window, type:
#     source rename_page_nets.tcl
#     rename_page_nets {{OLD_SIG1 NEW_SIG1} {OLD_SIG2 NEW_SIG2} ...}
#
#   Method 2: Load from mapping file
#     source rename_page_nets.tcl
#     rename_page_nets_from_file "mapping.txt"
#
#   Mapping file format (space or TAB separated):
#    OLD_NAME   NEW_NAME
#    DATA_IN    DATA_INPUT
#    CLK_OLD    CLK_NEW
#
#   Method 3: Interactive input
#     source rename_page_nets.tcl
#     rename_page_nets_interactive
#
###############################################################################

#==========================================================
# Core function: Rename net signal names on current page
# Parameters:
#   mapping_list - list of pairs {old_name new_name}
#   e.g. {{DATA_IN DATA_INPUT} {CLK_OLD CLK_NEW}}
# Returns:
#   Number of successfully renamed nets
#==========================================================
proc rename_page_nets {mapping_list} {
    set mod_count 0

    # Validate parameters
    if {[llength $mapping_list] == 0} {
        puts "ERROR: Signal name mapping list is empty!"
        puts "Usage: rename_page_nets {{OLD1 NEW1} {OLD2 NEW2} ...}"
        return 0
    }

    # Check if a design is open
    if {[catch {dbOpenDesign "" 0} design_id]} {
        puts "ERROR: Cannot open current design. Please make sure a schematic is open."
        return 0
    }

    # Get current page
    set page_id [dbGetCurrentPage]
    if {$page_id == 0} {
        puts "ERROR: Cannot get current page. Please make sure a schematic page is open."
        dbCloseDesign $design_id
        return 0
    }

    puts "=========================================="
    puts "Current page: [dbGetPageName $page_id]"
    puts "Searching all nets on current page for matching signal names..."
    puts "=========================================="

    # Iterate through all nets on the page
    set net_id [dbGetFirstNet $page_id]
    set found_any 0

    while {$net_id != 0} {
        # Get the net's displayed signal name (user-assigned name, not internal net name)
        set signal_name [dbGetNetSignalName $net_id]

        # If signal name is not empty, check if it's in the mapping list
        if {[string length $signal_name] > 0} {
            foreach pair $mapping_list {
                set old_name [lindex $pair 0]
                set new_name [lindex $pair 1]

                if {$signal_name == $old_name} {
                    # Found a match, perform rename
                    set ret [catch {dbSetNetSignalName $net_id $new_name} err_msg]

                    if {$ret == 0} {
                        incr mod_count
                        set found_any 1
                        puts "  [format "OK #%-3d: %-25s -> %s" $mod_count $signal_name $new_name]"
                    } else {
                        puts "  [format "FAILED: %-25s -> %s (error: %s)" $signal_name $new_name $err_msg]"
                    }
                    break
                }
            }
        }

        set net_id [dbGetNextNet $net_id]
    }

    if {$found_any == 0} {
        puts "No matching signal names found on current page."
        puts "Existing signal names on this page:"
        # Re-iterate to list all signal names for reference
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
    puts "Done! Successfully renamed $mod_count net signal name(s)."
    puts "=========================================="

    dbCloseDesign $design_id
    return $mod_count
}


#==========================================================
# Helper function: Read mapping pairs from file and execute rename
# Parameters:
#   filename - path to mapping file (absolute or relative)
#==========================================================
proc rename_page_nets_from_file {filename} {
    # Check if file exists
    if {![file exists $filename]} {
        puts "ERROR: File '$filename' does not exist!"
        return 0
    }

    # Open file
    if {[catch {open $filename r} fp]} {
        puts "ERROR: Cannot open file '$filename'!"
        return 0
    }

    set mapping_list {}
    set line_num 0

    while {[gets $fp line] >= 0} {
        incr line_num

        # Trim leading/trailing whitespace
        set line [string trim $line]

        # Skip empty lines and comment lines (starting with # or ;)
        if {[string length $line] == 0} {continue}
        if {[string match {#*} $line]} {continue}
        if {[string match {;*} $line]} {continue}

        # Split by whitespace
        set parts [regexp -all -inline {\S+} $line]
        set part_count [llength $parts]

        if {$part_count == 2} {
            set old_name [lindex $parts 0]
            set new_name [lindex $parts 1]
            lappend mapping_list [list $old_name $new_name]
        } elseif {$part_count > 2} {
            puts "WARNING: Line $line_num has extra fields, skipped: $line"
        } else {
            puts "WARNING: Line $line_num invalid format (needs OLD_NAME NEW_NAME), skipped: $line"
        }
    }

    close $fp

    if {[llength $mapping_list] == 0} {
        puts "ERROR: No valid signal name mapping pairs found in file!"
        puts "Format per line: OLD_NAME NEW_NAME"
        return 0
    }

    puts "Loaded [llength $mapping_list] mapping pair(s) from '$filename':"
    foreach pair $mapping_list {
        puts "  [lindex $pair 0] -> [lindex $pair 1]"
    }

    # Call core function
    return [rename_page_nets $mapping_list]
}


#==========================================================
# Interactive mode: Manually input mapping pairs
#==========================================================
proc rename_page_nets_interactive {} {
    puts ""
    puts "=========================================="
    puts "Interactive signal name replacement"
    puts "(Enter empty line to finish)"
    puts "=========================================="

    set mapping_list {}

    while {1} {
        puts -nonewline "Enter OLD_NAME NEW_NAME (Enter to finish): "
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
            puts "  Added: $old_name -> $new_name"
        } else {
            puts "  Invalid format. Use: OLD_NAME NEW_NAME (space separated)"
        }
    }

    if {[llength $mapping_list] == 0} {
        puts "No mapping pairs entered, cancelled."
        return 0
    }

    puts "Total [llength $mapping_list] pair(s). Executing..."
    return [rename_page_nets $mapping_list]
}


#==========================================================
# Help information
#==========================================================
proc rename_page_nets_help {} {
    puts ""
    puts "======================================================================"
    puts " Cadence Concept HDL 16.6 - Batch rename net signal names on current page"
    puts "======================================================================"
    puts "Description: Rename net signal names on the current schematic page"
    puts "             from old names to new names (wire labels only)."
    puts ""
    puts "Usage:"
    puts ""
    puts "  1) Load the script:"
    puts "     > source rename_page_nets.tcl"
    puts ""
    puts "  2) Direct mapping list:"
    puts "     > rename_page_nets {{DATA_IN DATA_INPUT} {CLK_OLD CLK_NEW}}"
    puts ""
    puts "  3) Load from mapping file:"
    puts "     > rename_page_nets_from_file \"C:/mapping.txt\""
    puts ""
    puts "  4) Interactive input:"
    puts "     > rename_page_nets_interactive"
    puts ""
    puts "  5) Show this help:"
    puts "     > rename_page_nets_help"
    puts ""
    puts "Mapping file format (mapping.txt):"
    puts "  # comment line"
    puts "  DATA_IN   DATA_INPUT"
    puts "  CLK_OLD   CLK_NEW"
    puts "  RST_N     RESET_N"
    puts "======================================================================"
    puts ""
}


# Load message
puts ""
puts "----------------------------------------------------------------------"
puts " rename_page_nets.tcl loaded"
puts " Type rename_page_nets_help for help"
puts "----------------------------------------------------------------------"
puts ""