# Cadence Concept HDL Script Tools

[![GitHub](https://img.shields.io/badge/GitHub-hudlxyz%2Fconcept--hdl--tools-blue?logo=github)](https://github.com/hudlxyz/concept-hdl-tools)

A collection of automation scripts for **Cadence Allegro Design Entry HDL (Concept HDL) 16.6** schematic capture.

## Repository

- **GitHub**: [https://github.com/hudlxyz/concept-hdl-tools](https://github.com/hudlxyz/concept-hdl-tools)
- **Clone**: `git clone https://github.com/hudlxyz/concept-hdl-tools.git`

## Tools

### 1. rename_page_nets.tcl — Batch rename net signal names on current page

**Description**: Rename specified net signal names from old to new on the current schematic page.  
**Note**: Only modifies wire labels on the current page, NOT the global signal definitions.

#### Usage

**Method 1: Direct mapping list in command window**
```tcl
source rename_page_nets.tcl
rename_page_nets {{DATA_IN DATA_INPUT} {CLK_OLD CLK_NEW}}
```

**Method 2: Via mapping file**
```tcl
source rename_page_nets.tcl
rename_page_nets_from_file "mapping.txt"
```

Mapping file format (`mapping.txt`):
```
# comment line
DATA_IN   DATA_INPUT
CLK_OLD   CLK_NEW
RST_N     RESET_N
```

**Method 3: Interactive input**
```tcl
source rename_page_nets.tcl
rename_page_nets_interactive
```

## License

MIT